"""Validación de JWT emitidos por Keycloak y dependencias de autorización."""

import time
from dataclasses import dataclass, field

import httpx
from fastapi import Depends, HTTPException, Request, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import jwt
from jose.exceptions import JWTError
from sqlalchemy.orm import Session
from tpp_observability import tracing

from app.config import settings
from app.core.db import get_db

_ALLOWED_ALGORITHMS = {"RS256", "RS384", "RS512"}
_TECHNICAL_ROLES = {"offline_access", "uma_authorization"}
_REFRESH_COOLDOWN_SECONDS = 5.0

_bearer = HTTPBearer(auto_error=False)
_jwks_cache: dict = {"keys": None, "fetched_at": 0.0}

# Mapeo base de respaldo (US-06) mientras no exista definición personalizada en DB.
DEFAULT_ROLE_PERMISSIONS: dict[str, list[str]] = {
    "administrador": [
        "users.manage",
        "roles.manage",
        "domains.manage",
        "audit.view",
        "system.view",
        "models.manage",
        "predictions.use",
    ],
    "analista": ["models.manage", "predictions.use"],
    "operador": ["predictions.use"],
    "consulta": [],
}


@dataclass(frozen=True)
class CurrentUser:
    """Identidad autenticada extraída del access token de Keycloak."""

    id: str
    username: str
    email: str
    first_name: str
    last_name: str
    name: str
    roles: list[str] = field(default_factory=list)
    permissions: list[str] = field(default_factory=list)


def clear_jwks_cache() -> None:
    """Reinicia la caché de claves públicas (útil en pruebas)."""
    _jwks_cache["keys"] = None
    _jwks_cache["fetched_at"] = 0.0


def _is_technical_role(role: str) -> bool:
    return role in _TECHNICAL_ROLES or role.startswith("default-roles-")


def _filter_app_roles(raw_roles: list[str]) -> list[str]:
    return [r for r in raw_roles if isinstance(r, str) and not _is_technical_role(r)]


def _resolve_permissions_fallback(roles: list[str]) -> list[str]:
    perms: list[str] = []
    seen: set[str] = set()
    for role in roles:
        for perm in DEFAULT_ROLE_PERMISSIONS.get(role.lower(), []):
            if perm not in seen:
                seen.add(perm)
                perms.append(perm)
    return perms


def resolve_effective_permissions(db: Session, roles: list[str]) -> list[str]:
    """Calcula permisos efectivos según roles activos, permisos activos y módulos activos."""
    if not roles:
        return []
    try:
        from app.models.rbac import Module, Permission, Role, RolePermission

        normalized = [r.lower() for r in roles]
        active_roles = (
            db.query(Role)
            .filter(Role.active.is_(True))
            .all()
        )
        matching_role_ids = [
            r.id for r in active_roles if r.name.lower() in normalized or r.keycloak_name.lower() in normalized
        ]
        if not active_roles:
            return _resolve_permissions_fallback(roles)
        if not matching_role_ids:
            return []

        rows = (
            db.query(Permission.code)
            .join(Module, Permission.module_code == Module.code)
            .join(RolePermission, RolePermission.permission_code == Permission.code)
            .filter(
                RolePermission.role_id.in_(matching_role_ids),
                Permission.active.is_(True),
                Module.active.is_(True),
            )
            .distinct()
            .all()
        )
        return [row[0] for row in rows]
    except Exception:
        return _resolve_permissions_fallback(roles)


async def _get_http_client(request: Request) -> tuple[httpx.AsyncClient, bool]:
    client = getattr(request.app.state, "http_client", None)
    if client is not None:
        return client, False
    return httpx.AsyncClient(timeout=settings.KEYCLOAK_TIMEOUT_SECONDS), True


async def _get_jwks(request: Request, force_refresh: bool = False) -> list[dict]:
    now = time.monotonic()
    cached = _jwks_cache["keys"]
    expired = (now - _jwks_cache["fetched_at"]) > settings.KEYCLOAK_JWKS_TTL_SECONDS
    if cached is not None and not expired and not force_refresh:
        return cached

    url = f"{settings.KEYCLOAK_URL.rstrip('/')}/realms/{settings.KEYCLOAK_REALM}/protocol/openid-connect/certs"
    client, should_close = await _get_http_client(request)
    try:
        with tracing.trace(
            "keycloak.fetch_jwks",
            kind="client",
            attributes={"app.component": "auth", "keycloak.realm": settings.KEYCLOAK_REALM},
        ):
            response = await client.get(url)
            response.raise_for_status()
            keys = response.json()["keys"]
        _jwks_cache["keys"] = keys
        _jwks_cache["fetched_at"] = time.monotonic()
        return keys
    finally:
        if should_close:
            await client.aclose()


async def decode_keycloak_token(request: Request, token: str) -> dict:
    """Valida firma, vigencia e issuer (si está habilitado) de un JWT de Keycloak."""
    try:
        header = jwt.get_unverified_header(token)
        kid = header.get("kid")
        keys = await _get_jwks(request)
        key = next((k for k in keys if k.get("kid") == kid), None)

        if key is None and (time.monotonic() - _jwks_cache["fetched_at"]) > _REFRESH_COOLDOWN_SECONDS:
            keys = await _get_jwks(request, force_refresh=True)
            key = next((k for k in keys if k.get("kid") == kid), None)

        if key is None:
            raise JWTError("Clave de firma desconocida.")

        alg = key.get("alg", "RS256")
        if alg not in _ALLOWED_ALGORITHMS:
            raise JWTError("Algoritmo no permitido.")

        claims = jwt.decode(
            token,
            key,
            algorithms=[alg],
            options={"verify_aud": False, "verify_iss": False},
        )
        if settings.KEYCLOAK_VERIFY_ISSUER:
            allowed = {
                iss.strip().rstrip("/")
                for iss in settings.KEYCLOAK_ALLOWED_ISSUERS.split(",")
                if iss.strip()
            }
            token_iss = str(claims.get("iss", "")).rstrip("/")
            if token_iss not in allowed:
                raise JWTError("Issuer inválido.")
        return claims
    except (JWTError, httpx.HTTPError, KeyError, TypeError, ValueError) as exc:
        tracing.record_error(exc)
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="El token no es válido o expiró.",
        ) from None


async def get_current_user(
    request: Request,
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: Session = Depends(get_db),
) -> CurrentUser:
    """Dependencia FastAPI: exige Bearer JWT válido de Keycloak (401 si falta o es inválido)."""
    if credentials is None or credentials.scheme.lower() != "bearer" or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Esta operación requiere iniciar sesión.",
        )

    claims = await decode_keycloak_token(request, credentials.credentials)
    sub = claims.get("sub")
    if not sub:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="El token no es válido o expiró.",
        )

    roles = _filter_app_roles(claims.get("realm_access", {}).get("roles", []))
    username = claims.get("preferred_username") or ""
    first_name = claims.get("given_name") or ""
    last_name = claims.get("family_name") or ""
    full_name = claims.get("name") or f"{first_name} {last_name}".strip() or username or "Usuario"

    permissions = resolve_effective_permissions(db, roles)
    return CurrentUser(
        id=sub,
        username=username,
        email=claims.get("email") or "",
        first_name=first_name,
        last_name=last_name,
        name=full_name,
        roles=roles,
        permissions=permissions,
    )


def require_roles(*required_roles: str):
    """Exige que el usuario tenga al menos uno de los roles indicados (403 si no)."""
    expected = {r.lower() for r in required_roles}

    async def _dependency(user: CurrentUser = Depends(get_current_user)) -> CurrentUser:
        user_roles = {r.lower() for r in user.roles}
        if not user_roles.intersection(expected):
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="No tenés permisos para realizar esta acción.",
            )
        return user

    return _dependency


def require_permissions(*required_permissions: str):
    """Exige que el usuario cuente con todos los permisos efectivos indicados (403 si no)."""

    async def _dependency(user: CurrentUser = Depends(get_current_user)) -> CurrentUser:
        user_perms = set(user.permissions)
        if not all(perm in user_perms for perm in required_permissions):
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="No tenés permisos para realizar esta acción.",
            )
        return user

    return _dependency

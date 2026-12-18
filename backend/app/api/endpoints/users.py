"""Endpoints de Usuarios (US-01, US-02, US-03, US-04, US-08) con Keycloak como fuente de verdad."""

import asyncio
import re

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.core.exceptions import ApiFieldError
from app.core.security import CurrentUser, require_permissions
from app.models.rbac import Domain, Role
from app.services.audit import record_audit
from app.services.keycloak_admin import KeycloakAdminClient, get_keycloak_admin
from app.services.password_generator import generate_temporary_password

router = APIRouter()

_EMAIL_RE = re.compile(r"^[^\s@]+@[^\s@]+\.[^\s@]+$")


class UserCreatePayload(BaseModel):
    firstName: str
    lastName: str
    email: str
    active: bool = True
    roleIds: list[str]


class UserUpdatePayload(BaseModel):
    firstName: str
    lastName: str
    roleIds: list[str]


def _normalize_spaces(value: str) -> str:
    return re.sub(r"\s+", " ", value).strip()


def _normalize_email(value: str) -> str:
    return value.strip().lower()


def _validate_active_domain(db: Session, email: str) -> None:
    if not _EMAIL_RE.match(email):
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "Ingresá un email válido.", field="email")
    domain_name = email.rsplit("@", 1)[-1].lower()
    domain = db.get(Domain, domain_name)
    if domain is None or not domain.active:
        raise ApiFieldError(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "El dominio del email no está habilitado.",
            field="email",
        )


def _resolve_target_roles(
    db: Session, role_ids: list[str], allowed_inactive_ids: set[str] | None = None
) -> list[Role]:
    unique_ids = list(dict.fromkeys(role_ids))
    if not unique_ids:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "Debe asignarse al menos un rol.", field="roleIds")

    roles = db.query(Role).filter(Role.id.in_(unique_ids)).all()
    by_id = {r.id: r for r in roles}
    if len(by_id) != len(unique_ids):
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "Alguno de los roles seleccionados no existe.", field="roleIds")

    allowed_inactive = allowed_inactive_ids or set()
    for rid in unique_ids:
        role = by_id[rid]
        if not role.active and rid not in allowed_inactive:
            raise ApiFieldError(
                status.HTTP_422_UNPROCESSABLE_ENTITY,
                f"El rol '{role.name}' está inactivo y no puede asignarse.",
                field="roleIds",
            )
    return [by_id[rid] for rid in unique_ids]


def _map_kc_roles(kc_roles: list[dict], db_roles_by_kc: dict[str, Role]) -> list[dict]:
    mapped = []
    for kr in kc_roles:
        name = kr.get("name", "")
        if name in ("offline_access", "uma_authorization") or name.startswith("default-roles-"):
            continue
        db_role = db_roles_by_kc.get(name.lower())
        if db_role:
            mapped.append({"id": db_role.id, "name": db_role.name})
        else:
            mapped.append({"id": name, "name": name})
    return mapped


async def _serialize_user(
    kc_user: dict,
    kc: KeycloakAdminClient,
    db_roles_by_kc: dict[str, Role],
    include_security_detail: bool = False,
) -> dict:
    user_id = kc_user["id"]
    kc_roles, bf_status = await asyncio.gather(
        kc.get_user_realm_roles(user_id),
        kc.get_brute_force_status(user_id),
    )
    item = {
        "id": user_id,
        "firstName": kc_user.get("firstName") or "",
        "lastName": kc_user.get("lastName") or "",
        "email": kc_user.get("email") or kc_user.get("username") or "",
        "active": bool(kc_user.get("enabled", False)),
        "blocked": bool(bf_status.get("disabled", False)),
        "roles": _map_kc_roles(kc_roles, db_roles_by_kc),
    }
    if include_security_detail:
        item["failedAttempts"] = int(bf_status.get("numFailures", 0))
        item["mustChangePassword"] = "UPDATE_PASSWORD" in (kc_user.get("requiredActions") or [])
    return item


def _ensure_not_self(user_id: str, actor: CurrentUser) -> None:
    if user_id == actor.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No podés modificar ni ejecutar acciones administrativas sobre tu propio usuario.",
        )


@router.get("/users")
async def list_users(
    email: str = "",
    firstName: str = "",
    lastName: str = "",
    active: bool | None = None,
    blocked: bool | None = None,
    roleIds: str = "",
    sort: str = "email",
    order: str = "asc",
    page: int = Query(default=1, ge=1),
    pageSize: int = Query(default=10, ge=1, le=100),
    _actor: CurrentUser = Depends(require_permissions("users.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    raw_users = await kc.list_users()
    app_users = [
        u for u in raw_users
        if not str(u.get("username", "")).startswith("service-account-")
    ]
    db_roles_by_kc = {r.keycloak_name.lower(): r for r in db.query(Role).all()}
    enriched = await asyncio.gather(
        *(_serialize_user(u, kc, db_roles_by_kc, include_security_detail=False) for u in app_users)
    )

    email_q = email.strip().lower()
    first_q = firstName.strip().lower()
    last_q = lastName.strip().lower()
    wanted_roles = {r.strip() for r in roleIds.split(",") if r.strip()}

    filtered = []
    for u in enriched:
        if email_q and email_q not in u["email"].lower():
            continue
        if first_q and first_q not in u["firstName"].lower():
            continue
        if last_q and last_q not in u["lastName"].lower():
            continue
        if active is not None and u["active"] != active:
            continue
        if blocked is not None and u["blocked"] != blocked:
            continue
        if wanted_roles and not any(r["id"] in wanted_roles for r in u["roles"]):
            continue
        filtered.append(u)

    valid_sorts = {"email", "firstName", "lastName", "active", "blocked"}
    sort_key = sort if sort in valid_sorts else "email"
    reverse = order.lower() == "desc"
    filtered.sort(
        key=lambda u: (
            u[sort_key].lower() if isinstance(u[sort_key], str) else u[sort_key],
            u["email"].lower(),
        ),
        reverse=reverse,
    )

    total = len(filtered)
    max_page = max(1, (total + pageSize - 1) // pageSize) if total else 1
    current_page = min(page, max_page)
    start = (current_page - 1) * pageSize
    return {
        "items": filtered[start : start + pageSize],
        "total": total,
        "page": current_page,
        "pageSize": pageSize,
    }


@router.get("/users/{user_id}")
async def get_user(
    user_id: str,
    _actor: CurrentUser = Depends(require_permissions("users.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    kc_user = await kc.get_user(user_id)
    db_roles_by_kc = {r.keycloak_name.lower(): r for r in db.query(Role).all()}
    return await _serialize_user(kc_user, kc, db_roles_by_kc, include_security_detail=True)


@router.post("/users", status_code=status.HTTP_201_CREATED)
async def create_user(
    payload: UserCreatePayload,
    actor: CurrentUser = Depends(require_permissions("users.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    first_name = _normalize_spaces(payload.firstName)
    last_name = _normalize_spaces(payload.lastName)
    email = _normalize_email(payload.email)
    if not first_name:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "El nombre es obligatorio.", field="firstName")
    if not last_name:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "El apellido es obligatorio.", field="lastName")
    _validate_active_domain(db, email)
    target_roles = _resolve_target_roles(db, payload.roleIds)

    temp_password = generate_temporary_password()
    user_id = await kc.create_user(
        {
            "username": email,
            "email": email,
            "emailVerified": True,
            "firstName": first_name,
            "lastName": last_name,
            "enabled": payload.active,
            "requiredActions": ["UPDATE_PASSWORD"],
        }
    )
    await kc.set_password(user_id, temp_password, temporary=False)
    await kc.set_user_realm_roles(user_id, [r.keycloak_name for r in target_roles])

    record_audit(
        db,
        actor,
        "user.create",
        "user",
        user_id,
        {"email": email, "firstName": first_name, "lastName": last_name, "active": payload.active, "roles": [r.id for r in target_roles]},
    )

    kc_user = await kc.get_user(user_id)
    db_roles_by_kc = {r.keycloak_name.lower(): r for r in db.query(Role).all()}
    user_detail = await _serialize_user(kc_user, kc, db_roles_by_kc, include_security_detail=True)
    return {"user": user_detail, "temporaryPassword": temp_password}


@router.put("/users/{user_id}")
async def update_user(
    user_id: str,
    payload: UserUpdatePayload,
    actor: CurrentUser = Depends(require_permissions("users.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    _ensure_not_self(user_id, actor)
    first_name = _normalize_spaces(payload.firstName)
    last_name = _normalize_spaces(payload.lastName)
    if not first_name:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "El nombre es obligatorio.", field="firstName")
    if not last_name:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "El apellido es obligatorio.", field="lastName")

    kc_user = await kc.get_user(user_id)
    current_kc_roles = await kc.get_user_realm_roles(user_id)
    db_roles_by_kc = {r.keycloak_name.lower(): r for r in db.query(Role).all()}
    current_role_ids = {
        db_roles_by_kc[kr["name"].lower()].id
        for kr in current_kc_roles
        if kr["name"].lower() in db_roles_by_kc
    }
    target_roles = _resolve_target_roles(db, payload.roleIds, allowed_inactive_ids=current_role_ids)

    await kc.update_user(
        user_id,
        {
            "username": kc_user.get("username"),
            "email": kc_user.get("email"),
            "firstName": first_name,
            "lastName": last_name,
            "enabled": kc_user.get("enabled", True),
        },
    )
    await kc.set_user_realm_roles(user_id, [r.keycloak_name for r in target_roles])

    record_audit(
        db,
        actor,
        "user.update",
        "user",
        user_id,
        {
            "firstName": {"old": kc_user.get("firstName", ""), "new": first_name},
            "lastName": {"old": kc_user.get("lastName", ""), "new": last_name},
            "roles": {"old": sorted(current_role_ids), "new": [r.id for r in target_roles]},
        },
    )

    updated = await kc.get_user(user_id)
    return await _serialize_user(updated, kc, db_roles_by_kc, include_security_detail=True)


@router.post("/users/{user_id}/deactivate")
async def deactivate_user(
    user_id: str,
    actor: CurrentUser = Depends(require_permissions("users.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    _ensure_not_self(user_id, actor)
    kc_user = await kc.get_user(user_id)
    await kc.update_user(
        user_id,
        {
            "username": kc_user.get("username"),
            "email": kc_user.get("email"),
            "firstName": kc_user.get("firstName", ""),
            "lastName": kc_user.get("lastName", ""),
            "enabled": False,
        },
    )
    record_audit(db, actor, "user.deactivate", "user", user_id, {"active": {"old": kc_user.get("enabled", True), "new": False}})
    updated = await kc.get_user(user_id)
    db_roles_by_kc = {r.keycloak_name.lower(): r for r in db.query(Role).all()}
    return await _serialize_user(updated, kc, db_roles_by_kc, include_security_detail=True)


async def _issue_temporary_password(
    user_id: str,
    kc: KeycloakAdminClient,
    enable_user: bool,
) -> tuple[dict, str]:
    kc_user = await kc.get_user(user_id)
    temp_password = generate_temporary_password()
    await kc.clear_brute_force_status(user_id)
    await kc.set_password(user_id, temp_password, temporary=False)

    actions = list(dict.fromkeys([*(kc_user.get("requiredActions") or []), "UPDATE_PASSWORD"]))
    await kc.update_user(
        user_id,
        {
            "username": kc_user.get("username"),
            "email": kc_user.get("email"),
            "firstName": kc_user.get("firstName", ""),
            "lastName": kc_user.get("lastName", ""),
            "enabled": True if enable_user else kc_user.get("enabled", True),
            "requiredActions": actions,
        },
    )
    return await kc.get_user(user_id), temp_password


@router.post("/users/{user_id}/reactivate")
async def reactivate_user(
    user_id: str,
    actor: CurrentUser = Depends(require_permissions("users.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    _ensure_not_self(user_id, actor)
    updated, temp_password = await _issue_temporary_password(user_id, kc, enable_user=True)
    record_audit(db, actor, "user.reactivate", "user", user_id, {"active": True})
    db_roles_by_kc = {r.keycloak_name.lower(): r for r in db.query(Role).all()}
    user_detail = await _serialize_user(updated, kc, db_roles_by_kc, include_security_detail=True)
    return {"user": user_detail, "temporaryPassword": temp_password}


@router.post("/users/{user_id}/temporary-password")
async def generate_user_temporary_password(
    user_id: str,
    actor: CurrentUser = Depends(require_permissions("users.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    _ensure_not_self(user_id, actor)
    updated, temp_password = await _issue_temporary_password(user_id, kc, enable_user=False)
    record_audit(db, actor, "user.temporary_password", "user", user_id, {})
    db_roles_by_kc = {r.keycloak_name.lower(): r for r in db.query(Role).all()}
    user_detail = await _serialize_user(updated, kc, db_roles_by_kc, include_security_detail=True)
    return {"user": user_detail, "temporaryPassword": temp_password}

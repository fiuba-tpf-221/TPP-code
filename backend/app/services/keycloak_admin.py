"""Cliente asíncrono para Keycloak Admin REST API (Keycloak como único punto de verdad)."""

import time

import httpx
from fastapi import HTTPException, Request, status
from tpp_observability import tracing

from app.config import settings
from app.core.exceptions import ApiFieldError

_admin_token_cache: dict = {"token": None, "expires_at": 0.0}


def clear_admin_token_cache() -> None:
    """Reinicia la caché del token administrativo (útil en pruebas)."""
    _admin_token_cache["token"] = None
    _admin_token_cache["expires_at"] = 0.0


class KeycloakAdminClient:
    """Encapsula llamadas autenticadas a /admin/realms/{realm}/..."""

    def __init__(self, http_client: httpx.AsyncClient | None = None) -> None:
        self._http_client = http_client
        self._base_url = settings.KEYCLOAK_URL.rstrip("/")
        self._realm = settings.KEYCLOAK_REALM

    async def _request(self, method: str, path: str, **kwargs) -> httpx.Response:
        token = await self._get_admin_token()
        headers = {**kwargs.pop("headers", {}), "Authorization": f"Bearer {token}"}
        url = f"{self._base_url}{path}"
        own_client = self._http_client is None
        client = self._http_client or httpx.AsyncClient(timeout=settings.KEYCLOAK_TIMEOUT_SECONDS)
        try:
            with tracing.trace(
                "keycloak.admin_api",
                kind="client",
                attributes={"http.method": method, "keycloak.path": path},
            ):
                response = await client.request(method, url, headers=headers, **kwargs)
                if response.status_code == 401:
                    clear_admin_token_cache()
                    token = await self._get_admin_token()
                    headers["Authorization"] = f"Bearer {token}"
                    response = await client.request(method, url, headers=headers, **kwargs)
                return response
        except httpx.HTTPError as exc:
            tracing.record_error(exc)
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="El servicio de autenticación no está disponible.",
            ) from None
        finally:
            if own_client:
                await client.aclose()

    async def _get_admin_token(self) -> str:
        now = time.monotonic()
        if _admin_token_cache["token"] and now < _admin_token_cache["expires_at"]:
            return _admin_token_cache["token"]

        if not settings.KEYCLOAK_ADMIN_CLIENT_SECRET:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Falta configurar KEYCLOAK_ADMIN_CLIENT_SECRET para operar con Keycloak.",
            )

        token_url = f"{self._base_url}/realms/{self._realm}/protocol/openid-connect/token"
        own_client = self._http_client is None
        client = self._http_client or httpx.AsyncClient(timeout=settings.KEYCLOAK_TIMEOUT_SECONDS)
        try:
            response = await client.post(
                token_url,
                data={
                    "grant_type": "client_credentials",
                    "client_id": settings.KEYCLOAK_ADMIN_CLIENT_ID,
                    "client_secret": settings.KEYCLOAK_ADMIN_CLIENT_SECRET,
                },
            )
            if response.status_code >= 400:
                raise HTTPException(
                    status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                    detail="No se pudo autenticar el backend contra Keycloak Admin.",
                )
            data = response.json()
            ttl = max(30, int(data.get("expires_in", 60)) - 15)
            _admin_token_cache["token"] = data["access_token"]
            _admin_token_cache["expires_at"] = time.monotonic() + ttl
            return _admin_token_cache["token"]
        except httpx.HTTPError as exc:
            tracing.record_error(exc)
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="El servicio de autenticación no está disponible.",
            ) from None
        finally:
            if own_client:
                await client.aclose()

    # ── Usuarios ─────────────────────────────────────────────────────────────

    async def list_users(self, max_results: int = 1000) -> list[dict]:
        resp = await self._request(
            "GET",
            f"/admin/realms/{self._realm}/users",
            params={"max": max_results, "briefRepresentation": "false"},
        )
        resp.raise_for_status()
        return resp.json()

    async def get_user(self, user_id: str) -> dict:
        resp = await self._request("GET", f"/admin/realms/{self._realm}/users/{user_id}")
        if resp.status_code == 404:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el usuario.")
        resp.raise_for_status()
        return resp.json()

    async def create_user(self, payload: dict) -> str:
        resp = await self._request("POST", f"/admin/realms/{self._realm}/users", json=payload)
        if resp.status_code == 409:
            raise ApiFieldError(status.HTTP_409_CONFLICT, "Ya existe un usuario con ese email.", field="email")
        if resp.status_code >= 400:
            raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail="No se pudo crear el usuario en Keycloak.")
        location = resp.headers.get("Location", "")
        user_id = location.rstrip("/").split("/")[-1]
        if not user_id:
            raise HTTPException(status_code=status.HTTP_502_BAD_GATEWAY, detail="Keycloak no devolvió el identificador del usuario.")
        return user_id

    async def update_user(self, user_id: str, payload: dict) -> None:
        resp = await self._request("PUT", f"/admin/realms/{self._realm}/users/{user_id}", json=payload)
        if resp.status_code == 404:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el usuario.")
        resp.raise_for_status()

    async def set_password(self, user_id: str, password: str, temporary: bool = False) -> None:
        resp = await self._request(
            "PUT",
            f"/admin/realms/{self._realm}/users/{user_id}/reset-password",
            json={"type": "password", "value": password, "temporary": temporary},
        )
        if resp.status_code == 404:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el usuario.")
        resp.raise_for_status()

    async def get_user_realm_roles(self, user_id: str) -> list[dict]:
        resp = await self._request(
            "GET", f"/admin/realms/{self._realm}/users/{user_id}/role-mappings/realm"
        )
        if resp.status_code == 404:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el usuario.")
        resp.raise_for_status()
        return resp.json()

    async def set_user_realm_roles(self, user_id: str, target_role_names: list[str]) -> None:
        all_roles = {r["name"]: r for r in await self.list_realm_roles()}
        current_roles = await self.get_user_realm_roles(user_id)
        current_names = {r["name"] for r in current_roles}
        target_set = set(target_role_names)

        to_add = [all_roles[name] for name in target_set - current_names if name in all_roles]
        to_remove = [r for r in current_roles if r["name"] not in target_set and not r["name"].startswith("default-roles-")]

        if to_remove:
            resp = await self._request(
                "DELETE",
                f"/admin/realms/{self._realm}/users/{user_id}/role-mappings/realm",
                json=to_remove,
            )
            resp.raise_for_status()
        if to_add:
            resp = await self._request(
                "POST",
                f"/admin/realms/{self._realm}/users/{user_id}/role-mappings/realm",
                json=to_add,
            )
            resp.raise_for_status()

    async def get_brute_force_status(self, user_id: str) -> dict:
        resp = await self._request(
            "GET", f"/admin/realms/{self._realm}/attack-detection/brute-force/users/{user_id}"
        )
        if resp.status_code == 404:
            return {"disabled": False, "numFailures": 0}
        resp.raise_for_status()
        return resp.json()

    async def clear_brute_force_status(self, user_id: str) -> None:
        resp = await self._request(
            "DELETE", f"/admin/realms/{self._realm}/attack-detection/brute-force/users/{user_id}"
        )
        if resp.status_code not in (200, 204, 404):
            resp.raise_for_status()

    # ── Realm Roles ──────────────────────────────────────────────────────────

    async def list_realm_roles(self) -> list[dict]:
        resp = await self._request("GET", f"/admin/realms/{self._realm}/roles")
        resp.raise_for_status()
        return resp.json()

    async def create_realm_role(self, name: str, description: str) -> None:
        resp = await self._request(
            "POST",
            f"/admin/realms/{self._realm}/roles",
            json={"name": name, "description": description},
        )
        if resp.status_code == 409:
            return
        resp.raise_for_status()

    async def update_realm_role(self, role_name: str, description: str) -> None:
        resp = await self._request(
            "PUT",
            f"/admin/realms/{self._realm}/roles/{role_name}",
            json={"name": role_name, "description": description},
        )
        if resp.status_code != 404:
            resp.raise_for_status()

    async def delete_realm_role(self, role_name: str) -> None:
        resp = await self._request("DELETE", f"/admin/realms/{self._realm}/roles/{role_name}")
        if resp.status_code not in (200, 204, 404):
            resp.raise_for_status()

    async def count_users_in_role(self, role_name: str) -> int:
        resp = await self._request(
            "GET",
            f"/admin/realms/{self._realm}/roles/{role_name}/users",
            params={"max": 1000},
        )
        if resp.status_code == 404:
            return 0
        resp.raise_for_status()
        return len(resp.json())


def get_keycloak_admin(request: Request) -> KeycloakAdminClient:
    """Dependencia FastAPI que reutiliza el cliente HTTP compartido de la app."""
    http_client = getattr(request.app.state, "http_client", None)
    return KeycloakAdminClient(http_client=http_client)

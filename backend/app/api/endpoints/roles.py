"""Endpoints de Roles y Permisos (US-06 y US-07) sincronizados con Keycloak Realm Roles."""

import re
import unicodedata
import uuid

from fastapi import APIRouter, Depends, HTTPException, Query, Response, status
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.core.db import get_db
from app.core.exceptions import ApiFieldError
from app.core.security import CurrentUser, get_current_user, require_permissions
from app.models.rbac import Module, Permission, Role, RolePermission
from app.services.audit import record_audit
from app.services.keycloak_admin import KeycloakAdminClient, get_keycloak_admin

router = APIRouter()


class RoleCreatePayload(BaseModel):
    name: str
    description: str
    active: bool = True
    permissionCodes: list[str] = []


class RoleUpdatePayload(BaseModel):
    description: str
    permissionCodes: list[str] = []


def _normalize_spaces(value: str) -> str:
    return re.sub(r"\s+", " ", value).strip()


def _slugify_role(name: str) -> str:
    ascii_name = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode("ascii")
    slug = re.sub(r"[^a-z0-9]+", "_", ascii_name.lower()).strip("_")
    return slug or f"role_{uuid.uuid4().hex[:8]}"


def _require_roles_or_users_manage(user: CurrentUser = Depends(get_current_user)) -> CurrentUser:
    if not any(p in user.permissions for p in ("roles.manage", "users.manage")):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="No tenés permisos para realizar esta acción.")
    return user


def _validate_grantable_permissions(db: Session, codes: list[str], allowed_existing: set[str] | None = None) -> list[str]:
    grantable = {
        row[0]
        for row in db.query(Permission.code)
        .join(Module, Permission.module_code == Module.code)
        .filter(Permission.active.is_(True), Module.active.is_(True))
        .all()
    }
    existing = allowed_existing or set()
    unique_codes = list(dict.fromkeys(codes))
    invalid = [c for c in unique_codes if c not in grantable and c not in existing]
    if invalid:
        raise ApiFieldError(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            "Solo pueden asignarse permisos activos de módulos activos.",
            field="permissionCodes",
        )
    return unique_codes


async def _serialize_role_detail(role: Role, kc: KeycloakAdminClient) -> dict:
    users_count = await kc.count_users_in_role(role.keycloak_name)
    perm_codes = [rp.permission_code for rp in role.role_permissions]
    return {
        "id": role.id,
        "name": role.name,
        "description": role.description,
        "active": role.active,
        "protected": role.protected,
        "usersCount": users_count,
        "permissionsCount": len(perm_codes),
        "permissions": perm_codes,
    }


@router.get("/roles/options")
def list_role_options(
    _user: CurrentUser = Depends(_require_roles_or_users_manage),
    db: Session = Depends(get_db),
) -> list[dict]:
    roles = db.query(Role).order_by(Role.name.asc()).all()
    return [{"id": r.id, "name": r.name, "active": r.active} for r in roles]


@router.get("/permissions")
def list_permissions_catalog(
    _user: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
) -> list[dict]:
    modules = db.query(Module).order_by(Module.sort_order.asc()).all()
    perms = db.query(Permission).all()
    by_module: dict[str, list[dict]] = {}
    for p in perms:
        by_module.setdefault(p.module_code, []).append(
            {"code": p.code, "description": p.description, "active": p.active}
        )
    return [
        {
            "code": m.code,
            "name": m.name,
            "active": m.active,
            "permissions": by_module.get(m.code, []),
        }
        for m in modules
    ]


@router.get("/roles")
async def list_roles(
    name: str = "",
    description: str = "",
    active: bool | None = None,
    sort: str = "name",
    order: str = "asc",
    page: int = Query(default=1, ge=1),
    pageSize: int = Query(default=10, ge=1, le=100),
    _user: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    roles = db.query(Role).all()
    name_q = name.strip().lower()
    desc_q = description.strip().lower()

    items: list[dict] = []
    for r in roles:
        if name_q and name_q not in r.name.lower():
            continue
        if desc_q and desc_q not in r.description.lower():
            continue
        if active is not None and r.active != active:
            continue
        users_count = await kc.count_users_in_role(r.keycloak_name)
        items.append(
            {
                "id": r.id,
                "name": r.name,
                "description": r.description,
                "active": r.active,
                "protected": r.protected,
                "usersCount": users_count,
                "permissionsCount": len(r.role_permissions),
            }
        )

    valid_sorts = {"name", "description", "active", "usersCount", "permissionsCount"}
    sort_key = sort if sort in valid_sorts else "name"
    reverse = order.lower() == "desc"
    items.sort(
        key=lambda it: (
            it[sort_key].lower() if isinstance(it[sort_key], str) else it[sort_key],
            it["name"].lower(),
        ),
        reverse=reverse,
    )

    total = len(items)
    max_page = max(1, (total + pageSize - 1) // pageSize) if total else 1
    current_page = min(page, max_page)
    start = (current_page - 1) * pageSize
    return {
        "items": items[start : start + pageSize],
        "total": total,
        "page": current_page,
        "pageSize": pageSize,
    }


@router.get("/roles/{role_id}")
async def get_role(
    role_id: str,
    _user: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    role = db.get(Role, role_id)
    if role is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el rol.")
    return await _serialize_role_detail(role, kc)


@router.post("/roles", status_code=status.HTTP_201_CREATED)
async def create_role(
    payload: RoleCreatePayload,
    actor: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    norm_name = _normalize_spaces(payload.name)
    norm_desc = payload.description.strip()
    if not norm_name:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "El nombre es obligatorio.", field="name")
    if not norm_desc:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "La descripción es obligatoria.", field="description")

    existing = db.query(Role).all()
    if any(r.name.lower() == norm_name.lower() for r in existing):
        raise ApiFieldError(status.HTTP_409_CONFLICT, "Ya existe un rol con ese nombre.", field="name")

    perm_codes = _validate_grantable_permissions(db, payload.permissionCodes)
    role_id = _slugify_role(norm_name)
    while db.get(Role, role_id) is not None:
        role_id = f"{_slugify_role(norm_name)}_{uuid.uuid4().hex[:4]}"

    await kc.create_realm_role(role_id, norm_desc)
    role = Role(
        id=role_id,
        name=norm_name,
        keycloak_name=role_id,
        description=norm_desc,
        active=payload.active,
        protected=False,
    )
    db.add(role)
    db.flush()
    for code in perm_codes:
        db.add(RolePermission(role_id=role.id, permission_code=code))
    db.commit()
    db.refresh(role)

    record_audit(
        db,
        actor,
        "role.create",
        "role",
        role.id,
        {"name": role.name, "description": role.description, "active": role.active, "permissions": perm_codes},
    )
    return await _serialize_role_detail(role, kc)


@router.put("/roles/{role_id}")
async def update_role(
    role_id: str,
    payload: RoleUpdatePayload,
    actor: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    role = db.get(Role, role_id)
    if role is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el rol.")
    if role.protected:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="No se puede modificar un rol protegido.")

    norm_desc = payload.description.strip()
    if not norm_desc:
        raise ApiFieldError(status.HTTP_422_UNPROCESSABLE_ENTITY, "La descripción es obligatoria.", field="description")

    prev_perms = [rp.permission_code for rp in role.role_permissions]
    perm_codes = _validate_grantable_permissions(db, payload.permissionCodes, allowed_existing=set(prev_perms))

    prev_desc = role.description
    await kc.update_realm_role(role.keycloak_name, norm_desc)

    role.description = norm_desc
    db.query(RolePermission).filter(RolePermission.role_id == role.id).delete()
    for code in perm_codes:
        db.add(RolePermission(role_id=role.id, permission_code=code))
    db.commit()
    db.refresh(role)

    record_audit(
        db,
        actor,
        "role.update",
        "role",
        role.id,
        {
            "description": {"old": prev_desc, "new": norm_desc},
            "permissions": {"old": prev_perms, "new": perm_codes},
        },
    )
    return await _serialize_role_detail(role, kc)


@router.post("/roles/{role_id}/deactivate")
async def deactivate_role(
    role_id: str,
    actor: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    role = db.get(Role, role_id)
    if role is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el rol.")
    if role.protected:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="No se puede inactivar un rol protegido.")
    role.active = False
    db.commit()
    db.refresh(role)
    record_audit(db, actor, "role.deactivate", "role", role.id, {"active": {"old": True, "new": False}})
    return await _serialize_role_detail(role, kc)


@router.post("/roles/{role_id}/reactivate")
async def reactivate_role(
    role_id: str,
    actor: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> dict:
    role = db.get(Role, role_id)
    if role is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el rol.")
    role.active = True
    db.commit()
    db.refresh(role)
    record_audit(db, actor, "role.reactivate", "role", role.id, {"active": {"old": False, "new": True}})
    return await _serialize_role_detail(role, kc)


@router.delete("/roles/{role_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_role(
    role_id: str,
    actor: CurrentUser = Depends(require_permissions("roles.manage")),
    db: Session = Depends(get_db),
    kc: KeycloakAdminClient = Depends(get_keycloak_admin),
) -> Response:
    role = db.get(Role, role_id)
    if role is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No se encontró el rol.")
    if role.protected:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="No se puede eliminar un rol protegido.")

    users_count = await kc.count_users_in_role(role.keycloak_name)
    if users_count > 0:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="El rol tiene usuarios asignados. Primero deben quitarse todas las asignaciones.",
        )

    snapshot = {
        "name": role.name,
        "description": role.description,
        "active": role.active,
        "permissions": [rp.permission_code for rp in role.role_permissions],
    }
    await kc.delete_realm_role(role.keycloak_name)
    db.delete(role)
    db.commit()
    record_audit(db, actor, "role.delete", "role", role_id, snapshot)
    return Response(status_code=status.HTTP_204_NO_CONTENT)

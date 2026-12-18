"""Endpoints de identidad basada en Keycloak (sin login ni contraseñas locales)."""

from fastapi import APIRouter, Depends

from app.core.security import CurrentUser, get_current_user

router = APIRouter()


@router.get("/me")
def get_me(user: CurrentUser = Depends(get_current_user)) -> dict:
    """Devuelve la identidad autenticada desde Keycloak y sus permisos efectivos."""
    return {
        "id": user.id,
        "username": user.username,
        "email": user.email,
        "firstName": user.first_name,
        "lastName": user.last_name,
        "name": user.name,
        "roles": [{"id": r, "name": r} for r in user.roles],
        "permissions": user.permissions,
    }

from fastapi import APIRouter
from app.api.endpoints import auth, health, roles, users

api_router = APIRouter()
api_router.include_router(health.router, tags=["Health"])
api_router.include_router(auth.router, tags=["Auth"])
api_router.include_router(roles.router, tags=["Roles"])
api_router.include_router(users.router, tags=["Users"])

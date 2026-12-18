"""Pruebas de ABM de Usuarios y Roles contra Keycloak Admin API simulado."""

from fastapi.testclient import TestClient
import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.db import Base, get_db
from app.core.security import CurrentUser, get_current_user
from app.main import app
from app.services.keycloak_admin import get_keycloak_admin
from app.services.rbac_seed import seed_rbac_and_domains


class FakeKeycloakAdmin:
    def __init__(self) -> None:
        self.users: dict[str, dict] = {
            "admin-1": {
                "id": "admin-1",
                "username": "admin@tpp.com",
                "email": "admin@tpp.com",
                "firstName": "Admin",
                "lastName": "TPP",
                "enabled": True,
                "requiredActions": [],
            }
        }
        self.user_roles: dict[str, list[str]] = {"admin-1": ["administrador"]}
        self.passwords: dict[str, str] = {}
        self.brute_force: dict[str, dict] = {"admin-1": {"disabled": False, "numFailures": 0}}
        self.realm_roles: dict[str, dict] = {
            "administrador": {"name": "administrador", "description": "Admin"},
            "analista": {"name": "analista", "description": "Analista"},
            "operador": {"name": "operador", "description": "Operador"},
            "consulta": {"name": "consulta", "description": "Consulta"},
        }
        self._seq = 1

    async def list_users(self, max_results: int = 1000):
        return list(self.users.values())

    async def get_user(self, user_id: str):
        return self.users[user_id]

    async def create_user(self, payload: dict):
        self._seq += 1
        uid = f"u-{self._seq}"
        self.users[uid] = {"id": uid, **payload}
        self.user_roles[uid] = []
        self.brute_force[uid] = {"disabled": False, "numFailures": 0}
        return uid

    async def update_user(self, user_id: str, payload: dict):
        self.users[user_id].update(payload)

    async def set_password(self, user_id: str, password: str, temporary: bool = False):
        self.passwords[user_id] = password

    async def get_user_realm_roles(self, user_id: str):
        return [{"name": r} for r in self.user_roles.get(user_id, [])]

    async def set_user_realm_roles(self, user_id: str, target_role_names: list[str]):
        self.user_roles[user_id] = list(target_role_names)

    async def get_brute_force_status(self, user_id: str):
        return self.brute_force.get(user_id, {"disabled": False, "numFailures": 0})

    async def clear_brute_force_status(self, user_id: str):
        self.brute_force[user_id] = {"disabled": False, "numFailures": 0}

    async def list_realm_roles(self):
        return list(self.realm_roles.values())

    async def create_realm_role(self, name: str, description: str):
        self.realm_roles[name] = {"name": name, "description": description}

    async def update_realm_role(self, role_name: str, description: str):
        self.realm_roles[role_name]["description"] = description

    async def delete_realm_role(self, role_name: str):
        self.realm_roles.pop(role_name, None)

    async def count_users_in_role(self, role_name: str):
        return sum(1 for roles in self.user_roles.values() if role_name in roles)


@pytest.fixture()
def env(base_client):
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    Base.metadata.create_all(bind=engine)
    with TestingSessionLocal() as db:
        seed_rbac_and_domains(db)

    fake_kc = FakeKeycloakAdmin()
    actor = CurrentUser(
        id="admin-1",
        username="admin@tpp.com",
        email="admin@tpp.com",
        first_name="Admin",
        last_name="TPP",
        name="Admin TPP",
        roles=["administrador"],
        permissions=["users.manage", "roles.manage", "domains.manage", "audit.view", "system.view", "models.manage", "predictions.use"],
    )

    def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    app.dependency_overrides[get_current_user] = lambda: actor
    app.dependency_overrides[get_keycloak_admin] = lambda: fake_kc
    yield base_client, fake_kc
    app.dependency_overrides.clear()


def test_create_user_validates_active_domain_and_creates_in_keycloak(env):
    client, fake_kc = env
    bad = client.post(
        "/api/users",
        json={
            "firstName": "Juan",
            "lastName": "Perez",
            "email": "juan@viejo.com",
            "active": True,
            "roleIds": ["operador"],
        },
    )
    assert bad.status_code == 422
    assert bad.json()["field"] == "email"

    ok = client.post(
        "/api/users",
        json={
            "firstName": "  Juan   Carlos ",
            "lastName": "Perez",
            "email": "Juan@tpp.com",
            "active": True,
            "roleIds": ["operador"],
        },
    )
    assert ok.status_code == 201
    body = ok.json()
    assert body["user"]["email"] == "juan@tpp.com"
    assert body["user"]["firstName"] == "Juan Carlos"
    assert body["user"]["mustChangePassword"] is True
    assert len(body["temporaryPassword"]) == 16
    assert fake_kc.user_roles[body["user"]["id"]] == ["operador"]


def test_cannot_modify_or_deactivate_self(env):
    client, _ = env
    res = client.post("/api/users/admin-1/deactivate")
    assert res.status_code == 403
    res2 = client.put("/api/users/admin-1", json={"firstName": "X", "lastName": "Y", "roleIds": ["administrador"]})
    assert res2.status_code == 403


def test_role_lifecycle_and_protected_role(env):
    client, fake_kc = env
    assert client.delete("/api/roles/administrador").status_code == 403

    created = client.post(
        "/api/roles",
        json={"name": "Supervisor", "description": "Supervisa", "active": True, "permissionCodes": ["predictions.use"]},
    )
    assert created.status_code == 201
    role_id = created.json()["id"]
    assert role_id in fake_kc.realm_roles

    deactivated = client.post(f"/api/roles/{role_id}/deactivate")
    assert deactivated.status_code == 200
    assert deactivated.json()["active"] is False

    deleted = client.delete(f"/api/roles/{role_id}")
    assert deleted.status_code == 204
    assert role_id not in fake_kc.realm_roles

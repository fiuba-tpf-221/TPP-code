"""Pruebas de validación JWT contra JWKS de Keycloak, /api/me y protección de rutas."""

import base64
import time

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from fastapi.testclient import TestClient
from jose import jwt
import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.db import Base, get_db
from app.core.security import clear_jwks_cache
from app.main import app
from app.services.rbac_seed import seed_rbac_and_domains


def _b64uint(value: int) -> str:
    raw = value.to_bytes((value.bit_length() + 7) // 8, "big")
    return base64.urlsafe_b64encode(raw).rstrip(b"=").decode("ascii")


@pytest.fixture()
def rsa_pair():
    private_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    pub_numbers = private_key.public_key().public_numbers()
    jwk = {
        "kty": "RSA",
        "use": "sig",
        "alg": "RS256",
        "kid": "test-kid-1",
        "n": _b64uint(pub_numbers.n),
        "e": _b64uint(pub_numbers.e),
    }
    private_pem = private_key.private_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption(),
    )
    return private_pem, jwk


@pytest.fixture()
def client(base_client, rsa_pair, monkeypatch):
    _, jwk = rsa_pair
    clear_jwks_cache()

    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    Base.metadata.create_all(bind=engine)
    with TestingSessionLocal() as db:
        seed_rbac_and_domains(db)

    def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    async def fake_get_jwks(_request, force_refresh=False):
        return [jwk]

    monkeypatch.setattr("app.core.security._get_jwks", fake_get_jwks)
    app.dependency_overrides[get_db] = override_get_db
    yield base_client
    app.dependency_overrides.clear()


def _sign_token(private_key, extra_claims: dict | None = None, kid: str = "test-kid-1") -> str:
    now = int(time.time())
    claims = {
        "sub": "kc-user-1",
        "preferred_username": "testuser",
        "email": "testuser@tpp.com",
        "given_name": "Usuario",
        "family_name": "Prueba",
        "name": "Usuario Prueba",
        "realm_access": {"roles": ["administrador", "default-roles-tpp-realm", "offline_access"]},
        "iss": "http://localhost:8080/realms/tpp-realm",
        "iat": now,
        "exp": now + 300,
    }
    if extra_claims:
        claims.update(extra_claims)
    return jwt.encode(claims, private_key, algorithm="RS256", headers={"kid": kid})


def test_me_requires_bearer_token(client):
    res = client.get("/api/me")
    assert res.status_code == 401


def test_files_require_bearer_token(client):
    assert client.get("/files").status_code == 401
    assert client.post("/files/test-upload").status_code == 401


def test_health_is_public(client):
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["service"] == "backend-api"


def test_me_rejects_expired_token(client, rsa_pair):
    private_key, _ = rsa_pair
    token = _sign_token(private_key, {"exp": int(time.time()) - 10})
    res = client.get("/api/me", headers={"Authorization": f"Bearer {token}"})
    assert res.status_code == 401


def test_me_rejects_unknown_kid(client, rsa_pair):
    private_key, _ = rsa_pair
    token = _sign_token(private_key, kid="other-kid")
    res = client.get("/api/me", headers={"Authorization": f"Bearer {token}"})
    assert res.status_code == 401


def test_me_returns_identity_and_effective_permissions(client, rsa_pair):
    private_key, _ = rsa_pair
    token = _sign_token(private_key)
    res = client.get("/api/me", headers={"Authorization": f"Bearer {token}"})
    assert res.status_code == 200
    data = res.json()
    assert data["id"] == "kc-user-1"
    assert data["email"] == "testuser@tpp.com"
    assert data["roles"] == [{"id": "administrador", "name": "administrador"}]
    assert "users.manage" in data["permissions"]
    assert "roles.manage" in data["permissions"]
    assert "predictions.use" in data["permissions"]


def test_operador_cannot_access_users_or_roles(client, rsa_pair):
    private_key, _ = rsa_pair
    token = _sign_token(private_key, {"realm_access": {"roles": ["operador"]}})
    res_users = client.get("/api/users", headers={"Authorization": f"Bearer {token}"})
    res_roles = client.get("/api/roles", headers={"Authorization": f"Bearer {token}"})
    assert res_users.status_code == 403
    assert res_roles.status_code == 403

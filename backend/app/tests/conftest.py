"""Fixtures compartidos para pruebas del backend (mantiene un único lifespan para tracing)."""

from fastapi.testclient import TestClient
import pytest

from app.main import app


@pytest.fixture(scope="session")
def base_client():
    with TestClient(app) as tc:
        yield tc

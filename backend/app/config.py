from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    PROJECT_NAME: str = "FIUBA TPP - Platform API"
    API_PREFIX: str = "/api"
    API_V1_STR: str = "/api/v1"

    # Base de Datos PostGIS
    DATABASE_URL: str = "postgresql://user:password@postgres:5432/appdb"

    # Message Broker
    RABBITMQ_URL: str = "amqp://user:password@rabbitmq:5672/"

    # Storage MinIO
    MINIO_ENDPOINT: str = "minio:9000"
    MINIO_ROOT_USER: str = "minioadmin"
    MINIO_ROOT_PASSWORD: str = "minioadminpassword"

    # Keycloak (OIDC / JWKS y Admin REST API)
    KEYCLOAK_URL: str = "http://keycloak:8080"
    KEYCLOAK_REALM: str = "tpp-realm"
    KEYCLOAK_CLIENT_ID: str = "frontend-client"
    KEYCLOAK_JWKS_TTL_SECONDS: int = 300
    KEYCLOAK_TIMEOUT_SECONDS: float = 5.0
    KEYCLOAK_VERIFY_ISSUER: bool = False
    KEYCLOAK_ALLOWED_ISSUERS: str = "http://localhost:8080/realms/tpp-realm"
    KEYCLOAK_ADMIN_CLIENT_ID: str = "backend-admin"
    KEYCLOAK_ADMIN_CLIENT_SECRET: str = ""

    class Config:
        env_file = ".env"
        case_sensitive = True


settings = Settings()

"""Registro de auditoría de negocio (nunca almacena contraseñas ni secretos)."""

from sqlalchemy.orm import Session

from app.core.security import CurrentUser
from app.models.rbac import AuditEvent


def record_audit(
    db: Session,
    actor: CurrentUser,
    action: str,
    entity_type: str,
    entity_id: str,
    details: dict | None = None,
) -> None:
    """Persiste un evento de auditoría administrativa sin información sensible."""
    db.add(
        AuditEvent(
            actor_id=actor.id,
            actor_email=actor.email or actor.username,
            action=action,
            entity_type=entity_type,
            entity_id=entity_id,
            details=details or {},
        )
    )
    db.commit()

"""Modelos SQLAlchemy complementarios a Keycloak (catálogo US-06, roles, dominios y auditoría)."""

from datetime import datetime, timezone

from sqlalchemy import Boolean, Column, DateTime, ForeignKey, Integer, JSON, String, Text
from sqlalchemy.orm import relationship

from app.core.db import Base


class Module(Base):
    __tablename__ = "modules"

    code = Column(String(64), primary_key=True)
    name = Column(String(120), nullable=False)
    description = Column(Text, nullable=False, default="")
    active = Column(Boolean, nullable=False, default=True)
    sort_order = Column(Integer, nullable=False, default=0)

    permissions = relationship("Permission", back_populates="module")


class Permission(Base):
    __tablename__ = "permissions"

    code = Column(String(100), primary_key=True)
    description = Column(Text, nullable=False, default="")
    module_code = Column(String(64), ForeignKey("modules.code", ondelete="CASCADE"), nullable=False)
    active = Column(Boolean, nullable=False, default=True)

    module = relationship("Module", back_populates="permissions")


class Role(Base):
    __tablename__ = "roles"

    id = Column(String(64), primary_key=True)
    name = Column(String(120), nullable=False, unique=True)
    keycloak_name = Column(String(120), nullable=False, unique=True)
    description = Column(Text, nullable=False, default="")
    active = Column(Boolean, nullable=False, default=True)
    protected = Column(Boolean, nullable=False, default=False)

    role_permissions = relationship(
        "RolePermission",
        back_populates="role",
        cascade="all, delete-orphan",
    )


class RolePermission(Base):
    __tablename__ = "role_permissions"

    role_id = Column(String(64), ForeignKey("roles.id", ondelete="CASCADE"), primary_key=True)
    permission_code = Column(String(100), ForeignKey("permissions.code", ondelete="CASCADE"), primary_key=True)

    role = relationship("Role", back_populates="role_permissions")
    permission = relationship("Permission")


class Domain(Base):
    __tablename__ = "domains"

    name = Column(String(255), primary_key=True)
    active = Column(Boolean, nullable=False, default=True)


class AuditEvent(Base):
    __tablename__ = "audit_events"

    id = Column(Integer, primary_key=True, autoincrement=True)
    at = Column(DateTime(timezone=True), nullable=False, default=lambda: datetime.now(timezone.utc))
    actor_id = Column(String(128), nullable=False)
    actor_email = Column(String(255), nullable=True)
    action = Column(String(100), nullable=False)
    entity_type = Column(String(64), nullable=False)
    entity_id = Column(String(128), nullable=False)
    details = Column(JSON, nullable=False, default=dict)

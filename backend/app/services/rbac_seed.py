"""Semilla idempotente del catálogo de módulos, permisos, roles base y dominios."""

from sqlalchemy.orm import Session

from app.models.rbac import Domain, Module, Permission, Role, RolePermission

_MODULES = [
    ("administracion", "Administración", "Usuarios, roles, dominios y auditoría", True, 1),
    ("modelos", "Modelos", "Gestión de modelos", True, 2),
    ("prediccion", "Predicción", "Uso de modelos", True, 3),
]

_PERMISSIONS = [
    ("users.manage", "Gestión de usuarios", "administracion", True),
    ("roles.manage", "Gestión de roles", "administracion", True),
    ("domains.manage", "Gestión de dominios", "administracion", True),
    ("audit.view", "Consulta de auditoría", "administracion", True),
    ("system.view", "Consulta del sistema", "administracion", True),
    ("models.manage", "Gestión de modelos", "modelos", True),
    ("predictions.use", "Uso de modelos", "prediccion", True),
]

_ROLES = [
    (
        "administrador",
        "Administrador",
        "administrador",
        "Acceso total al sistema. Rol protegido: puede consultarse, pero no modificarse, inactivarse ni eliminarse.",
        True,
        True,
        [p[0] for p in _PERMISSIONS],
    ),
    (
        "analista",
        "Analista",
        "analista",
        "Gestiona modelos y utiliza las predicciones.",
        True,
        False,
        ["models.manage", "predictions.use"],
    ),
    (
        "operador",
        "Operador",
        "operador",
        "Utiliza los modelos de predicción.",
        True,
        False,
        ["predictions.use"],
    ),
    (
        "consulta",
        "Consulta",
        "consulta",
        "Acceso básico, sin permisos funcionales.",
        True,
        False,
        [],
    ),
]

_DOMAINS = [
    ("tpp.com", True),
    ("gmail.com", True),
    ("outlook.com", True),
    ("hotmail.com", True),
    ("yahoo.com", True),
    ("icloud.com", True),
    ("viejo.com", False),
]


def seed_rbac_and_domains(db: Session) -> None:
    """Inserta los registros iniciales solo si aún no existen."""
    for code, name, desc, active, order in _MODULES:
        if db.get(Module, code) is None:
            db.add(Module(code=code, name=name, description=desc, active=active, sort_order=order))

    db.flush()

    for code, desc, module_code, active in _PERMISSIONS:
        if db.get(Permission, code) is None:
            db.add(Permission(code=code, description=desc, module_code=module_code, active=active))

    db.flush()

    if db.query(Role).count() == 0:
        for role_id, name, kc_name, desc, active, protected, perm_codes in _ROLES:
            role = Role(
                id=role_id,
                name=name,
                keycloak_name=kc_name,
                description=desc,
                active=active,
                protected=protected,
            )
            db.add(role)
            db.flush()
            for p_code in perm_codes:
                db.add(RolePermission(role_id=role.id, permission_code=p_code))

    for domain_name, active in _DOMAINS:
        if db.get(Domain, domain_name) is None:
            db.add(Domain(name=domain_name, active=active))

    db.commit()

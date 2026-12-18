"""Generador criptográficamente seguro de contraseñas temporales (EDH-53)."""

import secrets
import string

_UPPER = string.ascii_uppercase
_LOWER = string.ascii_lowercase
_DIGITS = string.digits
_SPECIAL = "!@#$%^&*()-_=+"
_ALL = _UPPER + _LOWER + _DIGITS + _SPECIAL


def generate_temporary_password(length: int = 16) -> str:
    """Genera una contraseña de al menos 16 caracteres cumpliendo la política del realm."""
    if length < 12:
        raise ValueError("La longitud mínima requerida es 12 caracteres.")
    chars = [
        secrets.choice(_UPPER),
        secrets.choice(_LOWER),
        secrets.choice(_DIGITS),
        secrets.choice(_SPECIAL),
    ]
    chars.extend(secrets.choice(_ALL) for _ in range(length - len(chars)))
    secrets.SystemRandom().shuffle(chars)
    return "".join(chars)

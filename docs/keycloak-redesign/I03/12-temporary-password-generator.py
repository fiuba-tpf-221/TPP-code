"""EDH-53: referencia sin I/O ni persistencia. La política final pertenece a Keycloak."""
import secrets
import string

class TemporaryPasswordGenerator:
    UPPER = string.ascii_uppercase
    LOWER = string.ascii_lowercase
    DIGITS = string.digits
    SPECIAL = '#"!$%&/()=?|+*{}[]-_<>, ' .rstrip()
    ALPHABET = UPPER + LOWER + DIGITS + SPECIAL

    @classmethod
    def generate(cls) -> str:
        chars = [secrets.choice(group) for group in (cls.UPPER, cls.LOWER, cls.DIGITS, cls.SPECIAL)]
        chars.extend(secrets.choice(cls.ALPHABET) for _ in range(12))
        secrets.SystemRandom().shuffle(chars)
        return ''.join(chars)

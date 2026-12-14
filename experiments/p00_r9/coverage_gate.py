"""Evaluación experimental de cobertura con un mínimo fijo del 95 %."""


def meets_threshold(covered: int, total: int) -> bool:
    """Comprueba una proporción válida sin redondearla."""
    if type(covered) is not int or type(total) is not int:
        raise TypeError("Las cantidades deben ser enteros de Python")
    if total <= 0:
        raise ValueError("El total debe ser positivo")
    if not 0 <= covered <= total:
        raise ValueError("La cantidad cubierta debe estar entre cero y el total")
    return covered * 100 >= total * 95


def evaluate_gate(
    lines_covered: int, lines_total: int, branches_covered: int, branches_total: int
) -> bool:
    """Valida las dos métricas antes de combinar sus resultados."""
    lines_pass = meets_threshold(lines_covered, lines_total)
    branches_pass = meets_threshold(branches_covered, branches_total)
    return lines_pass and branches_pass

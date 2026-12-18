"""Excepciones HTTP con campo de formulario para alinear con ApiError del frontend."""

from fastapi import Request
from fastapi.responses import JSONResponse


class ApiFieldError(Exception):
    """Error HTTP 4xx que preserva `field` al nivel raíz del JSON."""

    def __init__(self, status_code: int, detail: str, field: str | None = None) -> None:
        self.status_code = status_code
        self.detail = detail
        self.field = field
        super().__init__(detail)


async def api_field_error_handler(_request: Request, exc: ApiFieldError) -> JSONResponse:
    content: dict = {"detail": exc.detail}
    if exc.field:
        content["field"] = exc.field
    return JSONResponse(status_code=exc.status_code, content=content)

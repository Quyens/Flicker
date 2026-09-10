"""
Central API Router for Flicker Backend
Supports HTTP methods, dynamic route matching, versioning, and middleware execution.
"""

import re
from typing import Any, Callable, Dict, List, Optional, Tuple
from ..utils.errors import NotFoundError, AppError
from ..schemas.envelope import error_response

class Route:
    def __init__(self, method: str, path: str, handler: Callable, is_public: bool = False):
        self.method = method.upper()
        self.path = path
        self.handler = handler
        self.is_public = is_public
        
        # Build regex for path parameter extraction (e.g., /movies/{id})
        regex_pattern = re.sub(r'\{([a-zA-Z0-9_]+)\}', r'(?P<\1>[^/]+)', path)
        self.pattern = re.compile(f"^{regex_pattern}$")

    def match(self, method: str, path: str) -> Optional[Dict[str, str]]:
        if self.method != method.upper():
            return None
        match = self.pattern.match(path)
        if match:
            return match.groupdict()
        return None

class Router:
    def __init__(self):
        self.routes: List[Route] = []

    def add_route(self, method: str, path: str, handler: Callable, is_public: bool = False):
        self.routes.append(Route(method, path, handler, is_public))

    def dispatch(self, method: str, path: str, request: Any) -> Tuple[int, Dict[str, Any], bool]:
        """
        Dispatches request to matching route.
        Returns: (status_code: int, response_payload: dict, is_public: bool)
        """
        # Strip trailing slash if present (unless path is "/")
        clean_path = path.rstrip("/") if len(path) > 1 else path

        for route in self.routes:
            params = route.match(method, clean_path)
            if params is not None:
                request.path_params = params
                try:
                    if not route.is_public:
                        from ..middleware.auth import authenticate_request
                        _, claims, profile_id = authenticate_request(getattr(request, "headers", {}))
                        request.user = claims
                        request.profile_id = profile_id

                    status_code, payload = route.handler(request)
                    return status_code, payload, route.is_public
                except AppError as ae:
                    return ae.status_code, error_response(ae.code, ae.message, ae.details), route.is_public
                except Exception as e:
                    return 500, error_response("INTERNAL_ERROR", f"An unexpected error occurred: {str(e)}"), route.is_public

        # Route Not Found
        err = NotFoundError(f"Route {method} {path} not found")
        return 404, error_response(err.code, err.message), True

router = Router()

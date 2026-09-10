#!/usr/bin/env python3
"""
Flicker Backend Application Entry Point
Production-ready, highly modular HTTP Server supporting clean routing, middleware pipeline,
rate limiting, CORS, error handling, and health verification.
"""

import json
import time
import urllib.parse
from http.server import HTTPServer, BaseHTTPRequestHandler
from typing import Any, Dict, Optional

from .config import settings
from .routes import router
from .middleware import (
    apply_cors_headers,
    rate_limiter,
    authenticate_request,
    RequestLogger
)
from .schemas.envelope import error_response
from .utils.errors import AppError, RateLimitError, UnauthorizedError
from .utils.logger import logger

class RequestContext:
    def __init__(
        self,
        method: str,
        path: str,
        headers: Dict[str, str],
        query_params: Dict[str, str],
        body: Optional[Dict[str, Any]],
        client_ip: str
    ):
        self.method = method
        self.path = path
        self.headers = headers
        self.query_params = query_params
        self.body = body
        self.client_ip = client_ip
        self.user: Optional[Dict[str, Any]] = None
        self.profile_id: Optional[str] = None
        self.path_params: Dict[str, str] = {}

class FlickerHTTPHandler(BaseHTTPRequestHandler):
    server_version = f"FlickerCore/{settings.APP_VERSION}"

    def log_message(self, format, *args):
        # Suppress default noisy BaseHTTPRequestHandler logs in favor of RequestLogger
        pass

    def _extract_request(self) -> RequestContext:
        parsed_url = urllib.parse.urlparse(self.path)
        path = parsed_url.path
        query_params = dict(urllib.parse.parse_qsl(parsed_url.query))
        
        headers = {k: v for k, v in self.headers.items()}
        client_ip = self.client_address[0] if self.client_address else "127.0.0.1"
        
        body = None
        content_length = self.headers.get('Content-Length')
        if content_length:
            try:
                length = int(content_length)
                raw_body = self.rfile.read(length).decode('utf-8')
                if raw_body.strip():
                    body = json.loads(raw_body)
            except Exception:
                body = None

        return RequestContext(
            method=self.command,
            path=path,
            headers=headers,
            query_params=query_params,
            body=body,
            client_ip=client_ip
        )

    def _send_response_envelope(
        self,
        status_code: int,
        payload: Dict[str, Any],
        rate_limit_headers: Optional[Dict[str, str]] = None
    ):
        response_data = json.dumps(payload, ensure_ascii=False).encode('utf-8')
        
        self.send_response(status_code)
        
        headers = {
            "Content-Type": "application/json; charset=utf-8",
            "Content-Length": str(len(response_data)),
        }
        headers = apply_cors_headers(headers, origin=self.headers.get("Origin", "*"))
        
        if rate_limit_headers:
            headers.update(rate_limit_headers)
            
        for header_key, header_val in headers.items():
            self.send_header(header_key, header_val)
            
        self.end_headers()
        self.wfile.write(response_data)

    def handle_request(self):
        start_time = time.time()
        req = self._extract_request()
        
        # 1. Handle CORS Preflight OPTIONS
        if req.method == "OPTIONS":
            cors_headers = apply_cors_headers({}, origin=self.headers.get("Origin", "*"))
            self.send_response(204)
            for k, v in cors_headers.items():
                self.send_header(k, v)
            self.end_headers()
            return

        rate_limit_info = {}
        error_msg = None

        try:
            # 2. Rate Limiting Check
            is_allowed, remaining, limit = rate_limiter.is_allowed(req.client_ip)
            rate_limit_info = {
                "X-RateLimit-Limit": str(limit),
                "X-RateLimit-Remaining": str(remaining),
                "X-RateLimit-Reset": "60"
            }
            if not is_allowed:
                raise RateLimitError()

            # 3. Route Dispatch
            status_code, payload, is_public = router.dispatch(req.method, req.path, req)

            # 4. Enforce Auth on Private Routes
            if not is_public:
                is_auth, user_claims, profile_id = authenticate_request(req.headers)
                req.user = user_claims
                req.profile_id = profile_id

            # 5. Send Response
            self._send_response_envelope(status_code, payload, rate_limit_info)

        except AppError as ae:
            status_code = ae.status_code
            error_msg = ae.message
            payload = error_response(ae.code, ae.message, ae.details)
            self._send_response_envelope(status_code, payload, rate_limit_info)
        except Exception as ex:
            status_code = 500
            error_msg = str(ex)
            payload = error_response("INTERNAL_ERROR", "An unexpected server error occurred.")
            self._send_response_envelope(status_code, payload, rate_limit_info)
        finally:
            duration_ms = (time.time() - start_time) * 1000
            RequestLogger.log_request(req.method, req.path, status_code, duration_ms, req.client_ip, error_msg)

    def do_GET(self):
        self.handle_request()

    def do_POST(self):
        self.handle_request()

    def do_PUT(self):
        self.handle_request()

    def do_PATCH(self):
        self.handle_request()

    def do_DELETE(self):
        self.handle_request()

    def do_OPTIONS(self):
        self.handle_request()

def create_server(host: str = None, port: int = None) -> HTTPServer:
    host = host or settings.HOST
    port = port or settings.PORT
    server = HTTPServer((host, port), FlickerHTTPHandler)
    return server

def run_server():
    server = create_server()
    logger.info(f"Starting {settings.APP_NAME} v{settings.APP_VERSION} on http://{settings.HOST}:{settings.PORT}")
    logger.info(f"Environment: {settings.ENV.upper()} | API Prefix: {settings.API_V1_PREFIX}")
    logger.info(f"Health check available at http://{settings.HOST}:{settings.PORT}/health")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        logger.info("Server shutting down gracefully...")
        server.server_close()

if __name__ == "__main__":
    run_server()

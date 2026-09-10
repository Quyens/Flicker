"""
Rate Limiting Middleware Foundation for Flicker
Implements an in-memory sliding window rate limiter per client IP / Token.
"""

import time
from typing import Dict, List, Tuple
from ..config import settings
from ..utils.errors import RateLimitError

class RateLimiter:
    def __init__(self):
        # Maps client_identifier -> list of request timestamps
        self.clients: Dict[str, List[float]] = {}
        self.window_seconds: int = 60

    def is_allowed(self, client_id: str, is_authenticated: bool = False) -> Tuple[bool, int, int]:
        """
        Checks if request is within allowed limits.
        Returns: (allowed: bool, remaining_requests: int, limit: int)
        """
        now = time.time()
        limit = settings.RATE_LIMIT_AUTHENTICATED if is_authenticated else settings.RATE_LIMIT_ANONYMOUS
        
        # Cleanup requests outside current window
        cutoff = now - self.window_seconds
        requests = [t for t in self.clients.get(client_id, []) if t > cutoff]
        
        if len(requests) >= limit:
            self.clients[client_id] = requests
            remaining = 0
            return False, remaining, limit
            
        requests.append(now)
        self.clients[client_id] = requests
        remaining = max(0, limit - len(requests))
        return True, remaining, limit

rate_limiter = RateLimiter()

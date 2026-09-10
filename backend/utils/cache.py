"""
High-performance In-Memory TTL Cache with ETag Support for Flicker Backend
Provides caching for read-heavy composite feeds like the Home screen.
"""

import time
import hashlib
import json
import threading
from typing import Any, Dict, Optional, Tuple

class CacheEntry:
    def __init__(self, value: Any, expires_at: float, etag: str):
        self.value = value
        self.expires_at = expires_at
        self.etag = etag
        self.created_at = time.time()

    def is_expired(self) -> bool:
        return time.time() > self.expires_at

class TTLCache:
    def __init__(self, default_ttl_seconds: int = 60):
        self.default_ttl = default_ttl_seconds
        self._lock = threading.Lock()
        self._store: Dict[str, CacheEntry] = {}
        self._hits = 0
        self._misses = 0

    def _compute_etag(self, value: Any) -> str:
        try:
            serialized = json.dumps(value, sort_keys=True, default=str).encode('utf-8')
            return hashlib.md5(serialized).hexdigest()
        except Exception:
            return hashlib.md5(str(time.time()).encode('utf-8')).hexdigest()

    def get(self, key: str) -> Optional[Tuple[Any, str, bool]]:
        """
        Retrieves cached entry.
        Returns: (value, etag, is_hit) or None if expired/not found.
        """
        with self._lock:
            entry = self._store.get(key)
            if entry is None:
                self._misses += 1
                return None
            
            if entry.is_expired():
                del self._store[key]
                self._misses += 1
                return None
            
            self._hits += 1
            return entry.value, entry.etag, True

    def set(self, key: str, value: Any, ttl_seconds: Optional[int] = None) -> str:
        """Stores value in cache with TTL and generates an ETag."""
        ttl = ttl_seconds if ttl_seconds is not None else self.default_ttl
        etag = self._compute_etag(value)
        expires_at = time.time() + ttl
        with self._lock:
            self._store[key] = CacheEntry(value=value, expires_at=expires_at, etag=etag)
        return etag

    def invalidate(self, key: str) -> bool:
        """Removes a single key from cache."""
        with self._lock:
            return self._store.pop(key, None) is not None

    def clear(self):
        """Clears all cached entries and resets metrics."""
        with self._lock:
            self._store.clear()
            self._hits = 0
            self._misses = 0

    def stats(self) -> Dict[str, Any]:
        with self._lock:
            return {
                "hits": self._hits,
                "misses": self._misses,
                "keysCount": len(self._store)
            }

home_cache = TTLCache(default_ttl_seconds=60)
movie_detail_cache = TTLCache(default_ttl_seconds=300)

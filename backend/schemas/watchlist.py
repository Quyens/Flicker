"""
Watchlist Request Schemas & Input Validators
Validates query parameters, pagination, sorting, and body payloads for Watchlist APIs.
"""

import json
from typing import Any, Dict, Optional
from ..utils.errors import ValidationError

ALLOWED_SORT_FIELDS = {"added_at", "rating", "title", "release_year", "release_date"}
ALLOWED_SORT_ORDERS = {"asc", "desc"}

def validate_watchlist_query(params: Dict[str, Any]) -> Dict[str, Any]:
    """Validates and sanitizes query parameters for GET /api/v1/watchlist."""
    validated: Dict[str, Any] = {}

    # Page
    page_val = params.get("page", 1)
    try:
        page = int(page_val)
        if page < 1:
            raise ValidationError("Page must be a positive integer greater than or equal to 1", details=[{"field": "page"}])
        validated["page"] = page
    except (ValueError, TypeError):
        raise ValidationError("Page must be a valid integer", details=[{"field": "page"}])

    # Limit (Max 50 to prevent unbounded queries)
    limit_val = params.get("limit", 20)
    try:
        limit = int(limit_val)
        if limit < 1 or limit > 50:
            raise ValidationError("Limit must be between 1 and 50", details=[{"field": "limit"}])
        validated["limit"] = limit
    except (ValueError, TypeError):
        raise ValidationError("Limit must be a valid integer", details=[{"field": "limit"}])

    # Sort By
    sort_by = str(params.get("sortBy", "added_at")).strip().lower()
    if sort_by not in ALLOWED_SORT_FIELDS:
        raise ValidationError(
            f"Invalid sortBy field '{sort_by}'. Allowed fields: {', '.join(sorted(ALLOWED_SORT_FIELDS))}",
            details=[{"field": "sortBy"}]
        )
    validated["sortBy"] = sort_by

    # Sort Order
    sort_order = str(params.get("sortOrder", "desc")).strip().lower()
    if sort_order not in ALLOWED_SORT_ORDERS:
        raise ValidationError(
            f"Invalid sortOrder '{sort_order}'. Must be 'asc' or 'desc'",
            details=[{"field": "sortOrder"}]
        )
    validated["sortOrder"] = sort_order

    # Optional Genre ID
    genre_id_val = params.get("genreId")
    if genre_id_val is not None and str(genre_id_val).strip() != "":
        try:
            genre_id = int(genre_id_val)
            if genre_id <= 0:
                raise ValidationError("genreId must be a positive integer", details=[{"field": "genreId"}])
            validated["genreId"] = genre_id
        except (ValueError, TypeError):
            raise ValidationError("genreId must be an integer", details=[{"field": "genreId"}])
    else:
        validated["genreId"] = None

    return validated

def validate_movie_id_param(movie_id: Any) -> str:
    """Validates movieId from path or query parameter."""
    if not movie_id or not isinstance(movie_id, str) or not movie_id.strip():
        raise ValidationError("Missing or invalid movieId parameter", details=[{"field": "movieId"}])
    clean = movie_id.strip()
    if len(clean) > 100:
        raise ValidationError("movieId exceeds maximum allowed length of 100 characters", details=[{"field": "movieId"}])
    return clean

def validate_add_watchlist_payload(body: Any) -> str:
    """Extracts and validates movieId from JSON body or dictionary."""
    data = body
    if isinstance(body, (bytes, bytearray)):
        try:
            raw_str = body.decode('utf-8') if body else "{}"
            data = json.loads(raw_str) if raw_str.strip() else {}
        except Exception:
            raise ValidationError("Malformed JSON request body", details=[{"field": "body"}])
    elif isinstance(body, str):
        try:
            data = json.loads(body) if body.strip() else {}
        except Exception:
            raise ValidationError("Malformed JSON request body", details=[{"field": "body"}])

    if not isinstance(data, dict):
        raise ValidationError("Request body must be a JSON object", details=[{"field": "body"}])

    movie_id = data.get("movieId")
    if not movie_id:
        raise ValidationError("Field 'movieId' is required", details=[{"field": "movieId"}])
    return validate_movie_id_param(movie_id)

"""
Search Request Validation and SQL Injection Defense Schemas
Enforces strict sanitization, bounded queries, and validation on search requests.
"""

import re
from typing import Any, Dict, Optional
from ..utils.errors import ValidationError

MAX_QUERY_LENGTH = 100
MAX_SEARCH_LIMIT = 50
VALID_SORT_FIELDS = {"relevance", "popularity", "rating", "release_year", "release_date", "title"}

# SQL Injection signature patterns to detect and neutralize
SQL_INJECTION_REGEX = re.compile(
    r"(\b(SELECT|INSERT|UPDATE|DELETE|DROP|UNION|ALTER|EXEC|TRUNCATE)\b)|(--|#|/\*|\*/|;|\bOR\s+[\'\"]?\d+[\'\"]?\s*=\s*[\'\"]?\d+)",
    re.IGNORECASE
)

def sanitize_query_string(raw_query: Any) -> str:
    """
    Sanitizes search query string against SQL injection, null-byte poisoning,
    and oversized payload attacks.
    """
    if raw_query is None:
        return ""
    if not isinstance(raw_query, str):
        raw_query = str(raw_query)

    # 1. Strip null bytes
    cleaned = raw_query.replace("\x00", "").strip()

    # 2. Length check (Prevent extremely large response / ReDoS)
    if len(cleaned) > MAX_QUERY_LENGTH:
        raise ValidationError(
            f"Search query length ({len(cleaned)}) exceeds maximum allowed length of {MAX_QUERY_LENGTH} characters",
            details=[{"field": "q", "message": f"Query cannot exceed {MAX_QUERY_LENGTH} characters"}]
        )

    # 3. Detect and neutralize blatant SQL injection syntax
    if SQL_INJECTION_REGEX.search(cleaned):
        # Discard dangerous SQL control tokens while keeping safe words
        cleaned = SQL_INJECTION_REGEX.sub("", cleaned).strip()

    return cleaned

def validate_search_params(params: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    """
    Validates and bounds search parameters for movie and people search.
    Enforces maximum limit of 50 items per page to prevent unbounded queries.
    """
    params = params or {}
    errors = []

    # 1. Query sanitization: q
    raw_q = params.get("q", "")
    try:
        query = sanitize_query_string(raw_q)
    except ValidationError as ve:
        raise ve

    # 2. Pagination: page
    page = 1
    raw_page = params.get("page")
    if raw_page is not None and str(raw_page).strip():
        try:
            page = int(raw_page)
            if page < 1:
                errors.append({"field": "page", "message": "Page must be an integer greater than or equal to 1"})
        except (ValueError, TypeError):
            errors.append({"field": "page", "message": "Page must be a valid integer"})

    # 3. Pagination: limit (Strictly clamped to MAX_SEARCH_LIMIT = 50)
    limit = 20
    raw_limit = params.get("limit")
    if raw_limit is not None and str(raw_limit).strip():
        try:
            parsed_limit = int(raw_limit)
            if parsed_limit < 1:
                errors.append({"field": "limit", "message": "Limit must be at least 1"})
            else:
                # Clamp to prevent unbounded database queries
                limit = min(MAX_SEARCH_LIMIT, parsed_limit)
        except (ValueError, TypeError):
            errors.append({"field": "limit", "message": "Limit must be a valid integer"})

    # 4. Filter: genre_id
    genre_id = None
    raw_genre = params.get("genre_id") or params.get("genreId")
    if raw_genre is not None and str(raw_genre).strip():
        try:
            genre_id = int(raw_genre)
            if genre_id <= 0:
                errors.append({"field": "genre_id", "message": "Genre ID must be a positive integer"})
        except (ValueError, TypeError):
            errors.append({"field": "genre_id", "message": "Genre ID must be a valid integer"})

    # 5. Filter: year
    year = None
    raw_year = params.get("year") or params.get("release_year")
    if raw_year is not None and str(raw_year).strip():
        year_str = str(raw_year).strip()
        if not year_str.isdigit() or len(year_str) != 4:
            errors.append({"field": "year", "message": "Year must be a 4-digit string (e.g. 2024)"})
        else:
            year = year_str

    # 6. Filter: country
    country = None
    raw_country = params.get("country")
    if raw_country is not None and str(raw_country).strip():
        c_str = str(raw_country).strip()
        if len(c_str) > 50:
            errors.append({"field": "country", "message": "Country cannot exceed 50 characters"})
        else:
            country = c_str

    # 7. Filter: min_rating
    min_rating = None
    raw_min_r = params.get("min_rating") or params.get("minRating")
    if raw_min_r is not None and str(raw_min_r).strip():
        try:
            min_rating = float(raw_min_r)
            if min_rating < 0.0 or min_rating > 10.0:
                errors.append({"field": "min_rating", "message": "Minimum rating must be between 0.0 and 10.0"})
        except (ValueError, TypeError):
            errors.append({"field": "min_rating", "message": "Minimum rating must be a valid number"})

    # 8. Filter: max_rating
    max_rating = None
    raw_max_r = params.get("max_rating") or params.get("maxRating")
    if raw_max_r is not None and str(raw_max_r).strip():
        try:
            max_rating = float(raw_max_r)
            if max_rating < 0.0 or max_rating > 10.0:
                errors.append({"field": "max_rating", "message": "Maximum rating must be between 0.0 and 10.0"})
        except (ValueError, TypeError):
            errors.append({"field": "max_rating", "message": "Maximum rating must be a valid number"})

    if min_rating is not None and max_rating is not None and min_rating > max_rating:
        errors.append({"field": "min_rating", "message": "Minimum rating cannot be greater than maximum rating"})

    # 9. Sorting
    sort_by = "relevance" if query else "popularity"
    sort_order = "desc"
    raw_sort = params.get("sort") or params.get("sort_by")
    if raw_sort is not None and isinstance(raw_sort, str) and raw_sort.strip():
        parts = raw_sort.strip().split(":")
        if len(parts) == 2:
            s_field, s_order = parts[0].strip().lower(), parts[1].strip().lower()
        else:
            s_field = parts[0].strip().lower()
            s_order = params.get("order", "desc").lower()

        # Support dotted notation e.g. popularity.desc
        dot_parts = s_field.split(".")
        if len(dot_parts) == 2:
            s_field, s_order = dot_parts[0].lower(), dot_parts[1].lower()

        if s_field not in VALID_SORT_FIELDS:
            errors.append({
                "field": "sort",
                "message": f"Invalid sort field '{s_field}'. Supported: {', '.join(sorted(VALID_SORT_FIELDS))}"
            })
        else:
            sort_by = s_field

        if s_order in ("asc", "desc"):
            sort_order = s_order
        else:
            errors.append({"field": "order", "message": "Sort order must be 'asc' or 'desc'"})

    if errors:
        raise ValidationError("Invalid search parameters", details=errors)

    return {
        "query": query,
        "genreId": genre_id,
        "year": year,
        "country": country,
        "minRating": min_rating,
        "maxRating": max_rating,
        "sortBy": sort_by,
        "sortOrder": sort_order,
        "page": page,
        "limit": limit
    }

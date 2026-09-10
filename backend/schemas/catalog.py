"""
Catalog Request Validation and Query Parsing Schemas
Enforces strict parameter validation for pagination, sorting, and filtering.
"""

from typing import Any, Dict, Optional, Tuple
from ..utils.errors import ValidationError

VALID_SORT_FIELDS = {"popularity", "rating", "release_year", "title", "release_date"}
VALID_CONTENT_TYPES = {"movie", "series"}

def parse_bool(value: Any) -> Optional[bool]:
    if value is None:
        return None
    if isinstance(value, bool):
        return value
    if isinstance(value, str):
        val = value.strip().lower()
        if val in ("true", "1", "yes"):
            return True
        if val in ("false", "0", "no"):
            return False
    return None

def validate_catalog_query(params: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    """
    Parses and validates catalog query parameters for filtering, sorting, and pagination.
    Raises ValidationError (HTTP 422) on malformed parameters.
    """
    params = params or {}
    errors = []

    # 1. Pagination: page
    page = 1
    raw_page = params.get("page")
    if raw_page is not None:
        try:
            page = int(raw_page)
            if page < 1:
                errors.append({"field": "page", "message": "Page must be an integer greater than or equal to 1"})
        except (ValueError, TypeError):
            errors.append({"field": "page", "message": "Page must be a valid integer"})

    # 2. Pagination: limit
    limit = 20
    raw_limit = params.get("limit")
    if raw_limit is not None:
        try:
            limit = int(raw_limit)
            if limit < 1 or limit > 100:
                errors.append({"field": "limit", "message": "Limit must be an integer between 1 and 100"})
        except (ValueError, TypeError):
            errors.append({"field": "limit", "message": "Limit must be a valid integer"})

    # 3. Sorting: sort or sort_by
    sort_by = "popularity"
    sort_order = "desc"
    raw_sort = params.get("sort") or params.get("sort_by")
    if raw_sort is not None and isinstance(raw_sort, str) and raw_sort.strip():
        parts = raw_sort.strip().split(":")
        if len(parts) == 2:
            s_field, s_order = parts[0].strip().lower(), parts[1].strip().lower()
        else:
            s_field, s_order = parts[0].strip().lower(), params.get("order", "desc").lower()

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

    # 5. Filter: type
    content_type = None
    raw_type = params.get("type")
    if raw_type is not None and str(raw_type).strip():
        val = str(raw_type).strip().lower()
        if val not in VALID_CONTENT_TYPES:
            errors.append({
                "field": "type",
                "message": f"Invalid type '{val}'. Supported types: {', '.join(sorted(VALID_CONTENT_TYPES))}"
            })
        else:
            content_type = val

    # 6. Filter: min_rating
    min_rating = None
    raw_rating = params.get("min_rating") or params.get("minRating")
    if raw_rating is not None and str(raw_rating).strip():
        try:
            min_rating = float(raw_rating)
            if min_rating < 0.0 or min_rating > 10.0:
                errors.append({"field": "min_rating", "message": "Minimum rating must be between 0.0 and 10.0"})
        except (ValueError, TypeError):
            errors.append({"field": "min_rating", "message": "Minimum rating must be a valid number"})

    # 7. Filter: release_year
    release_year = None
    raw_year = params.get("release_year") or params.get("year")
    if raw_year is not None and str(raw_year).strip():
        year_str = str(raw_year).strip()
        if not year_str.isdigit() or len(year_str) != 4:
            errors.append({"field": "release_year", "message": "Release year must be a 4-digit number"})
        else:
            release_year = year_str

    # 8. Filter: is_featured
    is_featured = parse_bool(params.get("is_featured") or params.get("isFeatured"))

    # 9. Filter: is_coming_soon
    is_coming_soon = parse_bool(params.get("is_coming_soon") or params.get("isComingSoon"))

    if errors:
        raise ValidationError("Invalid query parameters", details=errors)

    return {
        "page": page,
        "limit": limit,
        "sortBy": sort_by,
        "sortOrder": sort_order,
        "genreId": genre_id,
        "type": content_type,
        "minRating": min_rating,
        "releaseYear": release_year,
        "isFeatured": is_featured,
        "isComingSoon": is_coming_soon
    }

def validate_id_param(id_val: Any, param_name: str = "id") -> str:
    """Validates that a path parameter string is non-empty."""
    if not id_val or not isinstance(id_val, str) or not id_val.strip():
        raise ValidationError(f"Parameter '{param_name}' is required and cannot be empty", details=[
            {"field": param_name, "message": "Identifier is missing or blank"}
        ])
    return id_val.strip()

def validate_genre_id_param(genre_id_val: Any) -> int:
    """Validates that genre ID in path is a valid positive integer."""
    try:
        gid = int(genre_id_val)
        if gid <= 0:
            raise ValueError()
        return gid
    except (ValueError, TypeError):
        raise ValidationError(f"Invalid genre ID '{genre_id_val}'. Must be a positive integer", details=[
            {"field": "genre_id", "message": "Genre ID must be a positive integer"}
        ])

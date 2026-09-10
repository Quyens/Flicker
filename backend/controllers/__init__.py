from .base import BaseController
from .health_controller import HealthController, health_controller
from .auth_controller import AuthController, auth_controller
from .catalog_controller import CatalogController, catalog_controller
from .home_controller import HomeController, home_controller
from .search_controller import SearchController, search_controller
from .watchlist_controller import WatchlistController, watchlist_controller

__all__ = [
    "BaseController",
    "HealthController", "health_controller",
    "AuthController", "auth_controller",
    "CatalogController", "catalog_controller",
    "HomeController", "home_controller",
    "SearchController", "search_controller",
    "WatchlistController", "watchlist_controller"
]


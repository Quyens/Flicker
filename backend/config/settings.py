"""
Flicker Backend Environment Configuration
Manages environment variables, connection strings, and security parameters across Dev, Staging, and Prod.
"""

import os
from typing import List

class Settings:
    def __init__(self):
        self.APP_NAME: str = "Flicker Backend"
        self.APP_VERSION: str = "1.0.0"
        self.ENV: str = os.getenv("APP_ENV", "development").lower()
        self.HOST: str = os.getenv("HOST", "0.0.0.0")
        self.PORT: int = int(os.getenv("PORT", "8080"))
        self.API_V1_PREFIX: str = "/api/v1"

        # Database Configuration
        self.DB_HOST: str = os.getenv("DB_HOST", "localhost")
        self.DB_PORT: int = int(os.getenv("DB_PORT", "5432"))
        self.DB_NAME: str = os.getenv("DB_NAME", "flicker_dev")
        self.DB_USER: str = os.getenv("DB_USER", "flicker_admin")
        self.DB_PASSWORD: str = os.getenv("DB_PASSWORD", "flicker_dev_password_change_in_prod")
        self.DB_SSLMODE: str = os.getenv("DB_SSLMODE", "disable")

        # Security & JWT
        self.JWT_SECRET: str = os.getenv("JWT_SECRET", "flicker_dev_secret_key_change_in_production_min_32_bytes")
        self.JWT_ALGORITHM: str = "HS256"
        self.ACCESS_TOKEN_EXPIRE_MINUTES: int = 15
        self.REFRESH_TOKEN_EXPIRE_DAYS: int = 30

        # CORS
        raw_origins = os.getenv("CORS_ALLOWED_ORIGINS", "*")
        self.CORS_ALLOWED_ORIGINS: List[str] = [o.strip() for o in raw_origins.split(",") if o.strip()]

        # Rate Limiting (Requests per minute)
        self.RATE_LIMIT_ANONYMOUS: int = int(os.getenv("RATE_LIMIT_ANONYMOUS", "60"))
        self.RATE_LIMIT_AUTHENTICATED: int = int(os.getenv("RATE_LIMIT_AUTHENTICATED", "300"))

    @property
    def is_development(self) -> bool:
        return self.ENV == "development"

    @property
    def is_production(self) -> bool:
        return self.ENV == "production"

    @property
    def db_connection_url(self) -> str:
        return f"postgresql://{self.DB_USER}:{self.DB_PASSWORD}@{self.DB_HOST}:{self.DB_PORT}/{self.DB_NAME}?sslmode={self.DB_SSLMODE}"

settings = Settings()

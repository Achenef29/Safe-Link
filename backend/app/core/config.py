from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "SAFE-LINK API"
    app_env: str = "development"

    database_host: str
    database_port: int = 5432
    database_name: str = "postgres"
    database_user: str
    database_password: str
    database_ssl_mode: str = "require"

    supabase_url: str
    supabase_publishable_key: str

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )


@lru_cache
def get_settings() -> Settings:
    return Settings()

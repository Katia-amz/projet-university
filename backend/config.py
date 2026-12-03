import os
from datetime import timedelta

from psycopg2.extensions import make_dsn

def _env_bool(name, default=False):
    value = os.environ.get(name)
    if value is None:
        return default
    return value.strip().lower() in ("1", "true", "yes", "on")

def _required(name):
    value = os.environ.get(name)
    if not value:
        raise RuntimeError(f"Environment variable {name} is required.")
    return value

def database_dsn():
    url = os.environ.get("DATABASE_URL")
    if url:
        return url
    if not os.environ.get("POSTGRES_HOST"):
        raise RuntimeError(
            "Database not configured: set DATABASE_URL, or POSTGRES_HOST, "
            "POSTGRES_DB, POSTGRES_USER and POSTGRES_PASSWORD."
        )
    return make_dsn(
        host=_required("POSTGRES_HOST"),
        port=os.environ.get("POSTGRES_PORT", "5432"),
        dbname=_required("POSTGRES_DB"),
        user=_required("POSTGRES_USER"),
        password=_required("POSTGRES_PASSWORD"),
    )

def load_config():
    env = os.environ.get("APP_ENV", "production").lower()
    secret = os.environ.get("SECRET_KEY")
    if not secret:
        if env == "development":
            secret = "dev-only-insecure-key"
        else:
            raise RuntimeError("SECRET_KEY must be set (use a long random string).")
    return {
        "APP_ENV": env,
        "SECRET_KEY": secret,
        "DATABASE_DSN": database_dsn(),
        "SESSION_COOKIE_HTTPONLY": True,
        "SESSION_COOKIE_SAMESITE": "Lax",
        "SESSION_COOKIE_SECURE": _env_bool("SESSION_COOKIE_SECURE", False),
        "PERMANENT_SESSION_LIFETIME": timedelta(hours=8),
        "MAX_CONTENT_LENGTH": 64 * 1024,
        "TRUST_PROXY": _env_bool("TRUST_PROXY", False),
    }

import os
import sys
import time
from pathlib import Path

import psycopg2
from werkzeug.security import generate_password_hash

from config import database_dsn

def connect(dsn, attempts=30):
    for i in range(1, attempts + 1):
        try:
            return psycopg2.connect(dsn, connect_timeout=5)
        except psycopg2.OperationalError as exc:
            print(f"[init_db] database not ready ({i}/{attempts}): {str(exc).strip()}", flush=True)
            time.sleep(2)
    sys.exit("[init_db] database unreachable, giving up")

def main():
    conn = connect(database_dsn())
    with conn, conn.cursor() as cur:
        cur.execute(Path(__file__).parent / "sql" / "init.sql".read_text(encoding="utf-8"))
        username = os.environ.get("ADMIN_USERNAME", "").strip()
        password = os.environ.get("ADMIN_PASSWORD", "")
        if username and password:
            cur.execute(
                "INSERT INTO users (username, password_hash) VALUES (%s, %s) "
                "ON CONFLICT (username) DO NOTHING",
                (username, generate_password_hash(password)),
            )
            print(f"[init_db] administrator '{username}' ready", flush=True)
        else:
            print("[init_db] ADMIN_USERNAME / ADMIN_PASSWORD not set: no administrator created", flush=True)
    conn.close()
    print("[init_db] schema up to date", flush=True)

if __name__ == "__main__":
    main()

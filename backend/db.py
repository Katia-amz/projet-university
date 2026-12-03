import time

import psycopg2
import psycopg2.extras
from flask import current_app, g
from psycopg2 import pool

_pool = None

def _get_pool():
    global _pool
    if _pool is None:
        _pool = pool.ThreadedConnectionPool(
            1,
            8,
            dsn=current_app.config["DATABASE_DSN"],
            options="-c timezone=Africa/Algiers",
            connect_timeout=5,
        )
    return _pool

def get_db():
    if "db" not in g:
        p = _get_pool()
        for attempt in range(5):
            conn = None
            try:
                conn = p.getconn()
                with conn.cursor() as cur:
                    cur.execute("SELECT 1")
                conn.rollback()
                g.db = conn
                break
            except (psycopg2.OperationalError, psycopg2.InterfaceError):
                if conn is not None:
                    p.putconn(conn, close=True)
                time.sleep(0.5 * (attempt + 1))
        else:
            raise psycopg2.OperationalError("Could not obtain a database connection")
    return g.db

def close_db(_exc=None):
    conn = g.pop("db", None)
    if conn is None:
        return
    try:
        conn.rollback()
        _pool.putconn(conn)
    except (psycopg2.Error, pool.PoolError):
        try:
            _pool.putconn(conn, close=True)
        except pool.PoolError:
            pass

def fetch_all(sql, params=None):
    with get_db().cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
        cur.execute(sql, params)
        return cur.fetchall()

def fetch_one(sql, params=None):
    with get_db().cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
        cur.execute(sql, params)
        return cur.fetchone()

def execute(sql, params=None, returning=False):
    conn = get_db()
    try:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute(sql, params)
            row = cur.fetchone() if returning else None
        conn.commit()
        return row
    except Exception:
        conn.rollback()
        raise

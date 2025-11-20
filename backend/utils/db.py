# backend/utils/db.py
import os
from sqlalchemy import create_engine, text
from urllib.parse import quote_plus

DB_USER = os.getenv("DB_USER", "root")
DB_PASS = os.getenv("DB_PASS", "")
DB_HOST = os.getenv("DB_HOST", "127.0.0.1")
DB_PORT = os.getenv("DB_PORT", "3306")
DB_NAME = os.getenv("DB_NAME", "aimaintain")

# urlencode password (in case it has special chars)
pwd = quote_plus(DB_PASS)
SQLALCHEMY_DATABASE_URI = f"mysql+pymysql://{DB_USER}:{pwd}@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset=utf8mb4"

engine = create_engine(SQLALCHEMY_DATABASE_URI, pool_recycle=3600, pool_pre_ping=True)

def execute(sql, params=None):
    """Run a write query (insert/update/delete). Returns result proxy."""
    with engine.connect() as conn:
        res = conn.execute(text(sql), params or {})
        conn.commit()
        return res

def fetchall(sql, params=None):
    """Run a select and return list of dicts."""
    with engine.connect() as conn:
        res = conn.execute(text(sql), params or {})
        rows = [dict(r) for r in res.fetchall()]
        return rows

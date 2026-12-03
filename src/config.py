import os
import urllib.parse
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = Path(os.getenv("DATA_RAW_DIR", ROOT / "data" / "raw"))
INTERIM_DIR = ROOT / "data" / "interim"


def get_engine():
    from sqlalchemy import create_engine

    odbc = (
        f"DRIVER={{{os.getenv('SQL_DRIVER')}}};"
        f"SERVER={os.getenv('SQL_SERVER')};"
        f"DATABASE={os.getenv('SQL_DATABASE')};"
        "Trusted_Connection=yes;TrustServerCertificate=yes;"
    )
    return create_engine(
        "mssql+pyodbc:///?odbc_connect=" + urllib.parse.quote_plus(odbc),
        fast_executemany=True,
    )
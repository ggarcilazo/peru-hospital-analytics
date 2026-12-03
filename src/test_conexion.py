from sqlalchemy import text
from src.config import get_engine

with get_engine().connect() as c:
    print(c.execute(text("SELECT DB_NAME(), @@SERVERNAME")).fetchone())
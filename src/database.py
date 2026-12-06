import os

from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.engine import URL


# Find .env at the project root even when this file is run from another folder.
PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
load_dotenv(os.path.join(PROJECT_ROOT, ".env"))

required_settings = [
    "DB_HOST",
    "DB_PORT",
    "DB_NAME",
    "DB_USER",
    "DB_PASSWORD",
]

missing_settings = [
    setting for setting in required_settings
    if not os.getenv(setting)
]

if missing_settings:
    raise ValueError(
        "Missing database settings in the project-root .env file: "
        + ", ".join(missing_settings)
    )


# URL.create safely handles special characters in the password.
connection_url = URL.create(
    drivername="postgresql+psycopg2",
    username=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT")),
    database=os.getenv("DB_NAME"),
)

engine = create_engine(
    connection_url,
    pool_pre_ping=True,
)


if __name__ == "__main__":
    # A small connection check; it does not change database data.
    from sqlalchemy import text

    with engine.connect() as connection:
        version = connection.execute(text("SELECT version();")).scalar()

    print("Database connection successful.")
    print(version)
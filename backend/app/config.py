from functools import lru_cache
from pathlib import Path
from urllib.parse import quote_plus

from pydantic_settings import BaseSettings, SettingsConfigDict

PROJECT_ROOT = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    app_name: str = "Campus Equipment Inventory API"
    app_version: str = "1.0.0"
    sqlserver_server: str = "localhost"
    sqlserver_database: str = "CampusEquipmentDB"
    sqlserver_driver: str = "ODBC Driver 18 for SQL Server"
    sqlserver_trusted_connection: bool = True
    sqlserver_username: str = ""
    sqlserver_password: str = ""
    sqlserver_trust_server_certificate: bool = True

    model_config = SettingsConfigDict(
        env_file=PROJECT_ROOT / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def database_url(self) -> str:
        parts = [
            f"DRIVER={{{self.sqlserver_driver}}}",
            f"SERVER={self.sqlserver_server}",
            f"DATABASE={self.sqlserver_database}",
            "Encrypt=yes",
            f"TrustServerCertificate={'yes' if self.sqlserver_trust_server_certificate else 'no'}",
        ]
        if self.sqlserver_trusted_connection:
            parts.append("Trusted_Connection=yes")
        else:
            if not self.sqlserver_username:
                raise ValueError("SQLSERVER_USERNAME is required when SQL Authentication is enabled.")
            parts.extend([f"UID={self.sqlserver_username}", f"PWD={self.sqlserver_password}"])
        return "mssql+pyodbc:///?odbc_connect=" + quote_plus(";".join(parts) + ";")


@lru_cache
def get_settings() -> Settings:
    return Settings()

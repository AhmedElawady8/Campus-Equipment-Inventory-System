from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import text
from sqlalchemy.exc import OperationalError, SQLAlchemyError
from sqlalchemy.orm import Session

from backend.app.database import engine, get_db
from backend.app.repository import (
    DASHBOARD_SQL, EQUIPMENT_SQL, HISTORY_SQL, INVENTORY_SQL,
    STORES_SQL, STORE_VALUES_SQL, TRANSFERS_SQL,
    fetch_one, fetch_rows,
)
from backend.app.schemas import AddCartonsRequest, TransferRequest

router = APIRouter(prefix="/api", tags=["Inventory"])

GENERIC_DATABASE_ERROR = (
    "Database operation failed. Check the SQL Server connection, deployed objects, and request values."
)


def _execute_transactional_procedure(statement: str, params: dict) -> None:
    """Run a procedure that owns its BEGIN/COMMIT/ROLLBACK transaction.

    AUTOCOMMIT prevents the API's connection from wrapping the procedure in
    an additional caller-managed transaction.
    """
    with engine.connect() as connection:
        connection.execution_options(isolation_level="AUTOCOMMIT").execute(
            text(statement), params
        )


def _raise_procedure_http_error(exc: SQLAlchemyError) -> None:
    detail = _database_error_message(exc)
    if detail != GENERIC_DATABASE_ERROR:
        raise HTTPException(status_code=409, detail=detail)
    if isinstance(exc, OperationalError):
        raise HTTPException(
            status_code=503,
            detail="SQL Server is unavailable. Check the database service and connection settings.",
        )
    raise HTTPException(status_code=500, detail=detail)


def _database_error_message(exc: Exception) -> str:
    raw = str(getattr(exc, "orig", exc))
    known_messages = [
        "Equipment and store IDs are required.",
        "Source and destination stores must be different.",
        "Quantity must be a positive number.",
        "Inventory records must exist in both stores.",
        "Insufficient stock in the source store.",
        "Carton count must be between 1 and 5.",
        "Inventory record does not exist for this store and equipment.",
        "Inventory quantity cannot be negative.",
        "Cannot delete inventory rows with positive quantity.",
    ]
    for message in known_messages:
        if message.lower() in raw.lower():
            return message
    return GENERIC_DATABASE_ERROR


@router.get("/health")
def health(db: Session = Depends(get_db)):
    try:
        db.execute(text("SELECT 1"))
        return {"status": "ok", "database": "connected"}
    except SQLAlchemyError:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="API is running, but SQL Server is not reachable.",
        )


@router.get("/dashboard")
def dashboard(db: Session = Depends(get_db)):
    try:
        return fetch_one(db, DASHBOARD_SQL)
    except SQLAlchemyError:
        raise HTTPException(status_code=503, detail="Could not load dashboard data. Check SQL Server connection and schema.")


@router.get("/stores")
def stores(db: Session = Depends(get_db)):
    try:
        return fetch_rows(db, STORES_SQL)
    except SQLAlchemyError:
        raise HTTPException(status_code=503, detail="Could not load stores.")


@router.get("/equipment")
def equipment(db: Session = Depends(get_db)):
    try:
        return fetch_rows(db, EQUIPMENT_SQL)
    except SQLAlchemyError:
        raise HTTPException(status_code=503, detail="Could not load equipment.")


@router.get("/inventory")
def inventory(store_id: int | None = None, equipment_id: int | None = None, db: Session = Depends(get_db)):
    statement = INVENTORY_SQL.replace("ORDER BY s.StoreName, e.EquipmentName;", "")
    filters = []
    params = {}
    if store_id is not None:
        filters.append("i.StoreID = :store_id")
        params["store_id"] = store_id
    if equipment_id is not None:
        filters.append("i.EquipmentID = :equipment_id")
        params["equipment_id"] = equipment_id
    if filters:
        statement += " WHERE " + " AND ".join(filters)
    statement += " ORDER BY s.StoreName, e.EquipmentName;"
    try:
        return fetch_rows(db, statement, params)
    except SQLAlchemyError:
        raise HTTPException(status_code=503, detail="Could not load inventory.")


@router.get("/transfers")
def transfers(db: Session = Depends(get_db)):
    try:
        return fetch_rows(db, TRANSFERS_SQL)
    except SQLAlchemyError:
        raise HTTPException(status_code=503, detail="Could not load transfers.")


@router.get("/history")
def history(db: Session = Depends(get_db)):
    try:
        return fetch_rows(db, HISTORY_SQL)
    except SQLAlchemyError:
        raise HTTPException(status_code=503, detail="Could not load stock history.")


@router.get("/analytics/store-values")
def store_values(db: Session = Depends(get_db)):
    try:
        return fetch_rows(db, STORE_VALUES_SQL)
    except SQLAlchemyError:
        raise HTTPException(status_code=503, detail="Could not calculate store values. Deploy the Q5 scalar function first.")


@router.post("/inventory/add-cartons")
def add_cartons(payload: AddCartonsRequest):
    try:
        _execute_transactional_procedure(
            "EXEC dbo.usp_AddCartons @StoreID=:store_id, @EquipmentID=:equipment_id, @CartonCount=:carton_count",
            payload.model_dump(),
        )
        return {"message": "Cartons added successfully.", "units_added": payload.carton_count * 12}
    except SQLAlchemyError as exc:
        _raise_procedure_http_error(exc)


@router.post("/transfers")
def create_transfer(payload: TransferRequest):
    try:
        _execute_transactional_procedure(
            "EXEC dbo.usp_TransferStock "
            "@EquipmentID=:equipment_id, "
            "@SourceStoreID=:source_store_id, "
            "@DestinationStoreID=:destination_store_id, "
            "@Quantity=:quantity",
            payload.model_dump(),
        )
        return {"message": "Stock transfer completed successfully."}
    except SQLAlchemyError as exc:
        _raise_procedure_http_error(exc)

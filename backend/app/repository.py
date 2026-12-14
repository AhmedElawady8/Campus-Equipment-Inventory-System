from datetime import date, datetime
from decimal import Decimal
from typing import Any

from sqlalchemy import text
from sqlalchemy.orm import Session


def _json_value(value: Any) -> Any:
    # Keep SQL DECIMAL values exact in JSON. The frontend formats them for display.
    if isinstance(value, Decimal):
        return format(value, "f")
    # SQL Server stores CreatedAt and ChangedAt as UTC datetime2 values.
    if isinstance(value, datetime) and value.tzinfo is None:
        return value.isoformat() + "Z"
    if isinstance(value, (datetime, date)):
        return value.isoformat()
    return value


def fetch_rows(db: Session, statement: str, params: dict | None = None) -> list[dict]:
    result = db.execute(text(statement), params or {})
    return [
        {key: _json_value(value) for key, value in row.items()}
        for row in result.mappings().all()
    ]


def fetch_one(db: Session, statement: str, params: dict | None = None) -> dict:
    result = db.execute(text(statement), params or {})
    row = result.mappings().one()
    return {key: _json_value(value) for key, value in row.items()}


DASHBOARD_SQL = """
SELECT
    (SELECT COUNT(*) FROM dbo.Stores) AS store_count,
    (SELECT COUNT(*) FROM dbo.Equipment) AS equipment_count,
    (SELECT COUNT(*) FROM dbo.Inventory) AS inventory_records,
    (SELECT COALESCE(SUM(Quantity), 0) FROM dbo.Inventory) AS total_units,
    (
        SELECT COALESCE(SUM(CAST(i.Quantity AS decimal(18,2)) * e.UnitCost), 0)
        FROM dbo.Inventory AS i
        INNER JOIN dbo.Equipment AS e ON e.EquipmentID = i.EquipmentID
    ) AS inventory_value,
    (SELECT COUNT(*) FROM dbo.Transfers) AS transfer_count;
"""

STORES_SQL = """
SELECT StoreID AS store_id, StoreName AS store_name, City AS city
FROM dbo.Stores ORDER BY StoreName;
"""

EQUIPMENT_SQL = """
SELECT EquipmentID AS equipment_id, EquipmentName AS equipment_name, UnitCost AS unit_cost
FROM dbo.Equipment ORDER BY EquipmentName;
"""

INVENTORY_SQL = """
SELECT
    i.StoreID AS store_id,
    s.StoreName AS store_name,
    i.EquipmentID AS equipment_id,
    e.EquipmentName AS equipment_name,
    i.Quantity AS quantity,
    e.UnitCost AS unit_cost,
    CAST(CAST(i.Quantity AS decimal(18,2)) * e.UnitCost AS decimal(18,2)) AS stock_value
FROM dbo.Inventory AS i
INNER JOIN dbo.Stores AS s ON s.StoreID = i.StoreID
INNER JOIN dbo.Equipment AS e ON e.EquipmentID = i.EquipmentID
ORDER BY s.StoreName, e.EquipmentName;
"""

TRANSFERS_SQL = """
SELECT TOP (200)
    t.TransferID AS transfer_id,
    t.EquipmentID AS equipment_id,
    e.EquipmentName AS equipment_name,
    t.SourceStoreID AS source_store_id,
    source_store.StoreName AS source_store,
    t.DestinationStoreID AS destination_store_id,
    destination_store.StoreName AS destination_store,
    t.Quantity AS quantity,
    t.CreatedAt AS created_at
FROM dbo.Transfers AS t
INNER JOIN dbo.Equipment AS e ON e.EquipmentID = t.EquipmentID
INNER JOIN dbo.Stores AS source_store ON source_store.StoreID = t.SourceStoreID
INNER JOIN dbo.Stores AS destination_store ON destination_store.StoreID = t.DestinationStoreID
ORDER BY t.TransferID DESC;
"""

HISTORY_SQL = """
SELECT TOP (200)
    h.HistoryID AS history_id,
    h.StoreID AS store_id,
    s.StoreName AS store_name,
    h.EquipmentID AS equipment_id,
    e.EquipmentName AS equipment_name,
    h.OldQuantity AS old_quantity,
    h.NewQuantity AS new_quantity,
    h.NewQuantity - h.OldQuantity AS quantity_delta,
    h.ChangedAt AS changed_at
FROM dbo.StockHistory AS h
INNER JOIN dbo.Stores AS s ON s.StoreID = h.StoreID
INNER JOIN dbo.Equipment AS e ON e.EquipmentID = h.EquipmentID
ORDER BY h.HistoryID DESC;
"""

STORE_VALUES_SQL = """
SELECT s.StoreID AS store_id, s.StoreName AS store_name, s.City AS city,
       dbo.fn_StoreInventoryValue(s.StoreID) AS inventory_value
FROM dbo.Stores AS s
ORDER BY inventory_value DESC;
"""

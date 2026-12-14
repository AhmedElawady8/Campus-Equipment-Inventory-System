USE CampusEquipmentDB;
GO

/* Q1: Group inventory by store; keep stores with total value > 10000. */
SELECT s.StoreID, s.StoreName,
       SUM(i.Quantity) AS TotalUnits,
       SUM(CAST(i.Quantity AS decimal(18,2)) * e.UnitCost) AS TotalInventoryValue
FROM dbo.Stores AS s
JOIN dbo.Inventory AS i ON i.StoreID = s.StoreID
JOIN dbo.Equipment AS e ON e.EquipmentID = i.EquipmentID
GROUP BY s.StoreID, s.StoreName
HAVING SUM(CAST(i.Quantity AS decimal(18,2)) * e.UnitCost) > 10000
ORDER BY TotalInventoryValue DESC;
GO

/* Q2: Below the average quantity for the same equipment across stores. */
SELECT i.StoreID, i.EquipmentID, i.Quantity
FROM dbo.Inventory AS i
WHERE i.Quantity <
(
    SELECT AVG(CAST(i2.Quantity AS decimal(18,2)))
    FROM dbo.Inventory AS i2
    WHERE i2.EquipmentID = i.EquipmentID
)
ORDER BY i.EquipmentID, i.StoreID;
GO

/* Q3: Positive-stock equipment in store 1 but not positive-stock in store 2. */
SELECT EquipmentID
FROM dbo.Inventory
WHERE StoreID = 1 AND Quantity > 0
EXCEPT
SELECT EquipmentID
FROM dbo.Inventory
WHERE StoreID = 2 AND Quantity > 0;
GO

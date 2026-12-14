USE CampusEquipmentDB;
GO

/* Q5: Scalar function returns one inventory value for one store, or zero. */
CREATE OR ALTER FUNCTION dbo.fn_StoreInventoryValue(@StoreID int)
RETURNS decimal(18,2)
AS
BEGIN
    DECLARE @TotalValue decimal(18,2);
    SELECT @TotalValue = SUM(CAST(i.Quantity AS decimal(18,2)) * e.UnitCost)
    FROM dbo.Inventory AS i
    JOIN dbo.Equipment AS e ON e.EquipmentID = i.EquipmentID
    WHERE i.StoreID = @StoreID;
    RETURN ISNULL(@TotalValue, 0);
END;
GO

SELECT s.StoreID, s.StoreName,
       dbo.fn_StoreInventoryValue(s.StoreID) AS TotalInventoryValue
FROM dbo.Stores AS s
ORDER BY s.StoreID;
GO

/* Q6: Inline table-valued function returns stores with positive stock for an item. */
CREATE OR ALTER FUNCTION dbo.fn_EquipmentStockByStore(@EquipmentID int)
RETURNS TABLE
AS
RETURN
(
    SELECT s.StoreName, i.Quantity
    FROM dbo.Inventory AS i
    JOIN dbo.Stores AS s ON s.StoreID = i.StoreID
    WHERE i.EquipmentID = @EquipmentID
      AND i.Quantity > 0
);
GO

SELECT * FROM dbo.fn_EquipmentStockByStore(1) ORDER BY StoreName;
GO

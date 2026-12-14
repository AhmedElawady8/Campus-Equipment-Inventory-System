USE CampusEquipmentDB;
GO

/* Q8: Reject negative quantities, including multi-row UPDATE statements.
   inserted = new values; deleted = old values. Record actual changes only. */
CREATE OR ALTER TRIGGER dbo.trg_Inventory_AfterUpdate
ON dbo.Inventory
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted WHERE Quantity < 0)
    BEGIN
        ;THROW 50031, 'Inventory quantity cannot be negative.', 1;
    END;

    INSERT INTO dbo.StockHistory(StoreID, EquipmentID, OldQuantity, NewQuantity)
    SELECT i.StoreID, i.EquipmentID, d.Quantity, i.Quantity
    FROM inserted AS i
    INNER JOIN deleted AS d
        ON d.StoreID = i.StoreID
       AND d.EquipmentID = i.EquipmentID
    WHERE i.Quantity <> d.Quantity;
END;
GO

/* Q9: Reject the entire delete set if any selected row has positive stock.
   Otherwise explicitly delete the selected rows. */
CREATE OR ALTER TRIGGER dbo.trg_Inventory_InsteadOfDelete
ON dbo.Inventory
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted WHERE Quantity > 0)
    BEGIN
        ;THROW 50032, 'Cannot delete inventory rows with positive quantity.', 1;
    END;

    DELETE inventory_row
    FROM dbo.Inventory AS inventory_row
    INNER JOIN deleted AS selected_row
        ON selected_row.StoreID = inventory_row.StoreID
       AND selected_row.EquipmentID = inventory_row.EquipmentID;
END;
GO

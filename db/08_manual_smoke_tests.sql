/*
    ASSERTION-BASED SQL SMOKE TESTS
    WARNING: Run only on a disposable development/test database.
    This script changes sample quantities, deletes a zero-stock row, and
    creates/drops a temporary test trigger to prove Q10 rollback behavior.

    Prerequisites:
      - Run 00 through 07 in the README deployment order.
      - Run this script in SSMS against CampusEquipmentDB.
*/
USE CampusEquipmentDB;
GO
SET NOCOUNT ON;
GO

/* Verify required demo records exist. Reset the two Q10 test balances. */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1)
BEGIN
    ;THROW 51000, 'Smoke-test setup failed: Store 1 / Equipment 1 inventory row is missing.', 1;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 3 AND EquipmentID = 1)
BEGIN
    ;THROW 51000, 'Smoke-test setup failed: Store 3 / Equipment 1 inventory row is missing.', 1;
END;

UPDATE dbo.Inventory
SET Quantity = 100
WHERE StoreID = 1 AND EquipmentID = 1 AND Quantity <> 100;

UPDATE dbo.Inventory
SET Quantity = 50
WHERE StoreID = 3 AND EquipmentID = 1 AND Quantity <> 50;

/* Restore the zero-stock row used by Q9 and the Q10 missing-row test. */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 2 AND EquipmentID = 8)
BEGIN
    INSERT INTO dbo.Inventory(StoreID, EquipmentID, Quantity)
    VALUES (2, 8, 0);
END;
ELSE
BEGIN
    UPDATE dbo.Inventory
    SET Quantity = 0
    WHERE StoreID = 2 AND EquipmentID = 8 AND Quantity <> 0;
END;
GO

/* Q7: Two cartons must add 24 units and produce two history rows. */
DECLARE @Q7BeforeQuantity int;
DECLARE @Q7BeforeHistoryCount int;

SELECT @Q7BeforeQuantity = Quantity
FROM dbo.Inventory
WHERE StoreID = 1 AND EquipmentID = 1;

SELECT @Q7BeforeHistoryCount = COUNT(*)
FROM dbo.StockHistory;

EXEC dbo.usp_AddCartons
    @StoreID = 1,
    @EquipmentID = 1,
    @CartonCount = 2;

IF (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1) <> @Q7BeforeQuantity + 24
BEGIN
    ;THROW 51001, 'Q7 failed: two cartons must add exactly 24 units.', 1;
END;

IF (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q7BeforeHistoryCount + 2
BEGIN
    ;THROW 51002, 'Q7/Q8 failed: two WHILE iterations should create two StockHistory rows.', 1;
END;
PRINT 'PASS: Q7 adds 12 units per carton and Q8 records each iteration.';
GO

/* Q7: A missing carton count must be rejected with error 50021. */
DECLARE @Q7MissingCountError int = 0;
BEGIN TRY
    EXEC dbo.usp_AddCartons
        @StoreID = 1,
        @EquipmentID = 1;
END TRY
BEGIN CATCH
    SET @Q7MissingCountError = ERROR_NUMBER();
END CATCH;

IF @Q7MissingCountError <> 50021
BEGIN
    ;THROW 51003, 'Q7 failed: a missing carton count was not rejected as expected.', 1;
END;
PRINT 'PASS: Q7 rejects a missing carton count.';
GO

/* Q7: A missing inventory row must be rejected with error 50022. */
DECLARE @Q7MissingRowError int = 0;
BEGIN TRY
    EXEC dbo.usp_AddCartons
        @StoreID = 9999,
        @EquipmentID = 1,
        @CartonCount = 1;
END TRY
BEGIN CATCH
    SET @Q7MissingRowError = ERROR_NUMBER();
END CATCH;

IF @Q7MissingRowError <> 50022
BEGIN
    ;THROW 51004, 'Q7 failed: a missing inventory row was not rejected as expected.', 1;
END;
PRINT 'PASS: Q7 rejects a missing inventory row.';
GO

/* Q7: A carton count above five must be rejected with error 50021. */
DECLARE @Q7InvalidCountError int = 0;
BEGIN TRY
    EXEC dbo.usp_AddCartons
        @StoreID = 1,
        @EquipmentID = 1,
        @CartonCount = 6;
END TRY
BEGIN CATCH
    SET @Q7InvalidCountError = ERROR_NUMBER();
END CATCH;

IF @Q7InvalidCountError <> 50021
BEGIN
    ;THROW 51005, 'Q7 failed: a carton count of six was not rejected.', 1;
END;
PRINT 'PASS: Q7 rejects carton counts outside 1–5.';
GO

/* Q8: A valid single-row quantity change must create exactly one history row. */
DECLARE @Q8BeforeQuantity int;
DECLARE @Q8BeforeHistoryCount int;

SELECT @Q8BeforeQuantity = Quantity
FROM dbo.Inventory
WHERE StoreID = 1 AND EquipmentID = 1;

SELECT @Q8BeforeHistoryCount = COUNT(*)
FROM dbo.StockHistory;

UPDATE dbo.Inventory
SET Quantity = Quantity + 1
WHERE StoreID = 1 AND EquipmentID = 1;

IF (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1) <> @Q8BeforeQuantity + 1
BEGIN
    ;THROW 51006, 'Q8 failed: the valid quantity update did not persist.', 1;
END;

IF (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q8BeforeHistoryCount + 1
BEGIN
    ;THROW 51007, 'Q8 failed: the valid quantity update did not create exactly one history row.', 1;
END;
PRINT 'PASS: Q8 records a valid quantity change.';
GO

/* Q8: If one row in a multi-row UPDATE becomes negative, no row may change. */
DECLARE @Q8SourceBefore int;
DECLARE @Q8DestinationBefore int;
DECLARE @Q8HistoryBefore int;
DECLARE @Q8MultiRowError int = 0;

SELECT @Q8SourceBefore = Quantity
FROM dbo.Inventory
WHERE StoreID = 1 AND EquipmentID = 1;

SELECT @Q8DestinationBefore = Quantity
FROM dbo.Inventory
WHERE StoreID = 3 AND EquipmentID = 1;

SELECT @Q8HistoryBefore = COUNT(*)
FROM dbo.StockHistory;

BEGIN TRY
    UPDATE dbo.Inventory
    SET Quantity = CASE
        WHEN StoreID = 1 THEN -1
        ELSE Quantity + 5
    END
    WHERE EquipmentID = 1
      AND StoreID IN (1, 3);
END TRY
BEGIN CATCH
    SET @Q8MultiRowError = ERROR_NUMBER();
END CATCH;

IF @Q8MultiRowError <> 50031
BEGIN
    ;THROW 51008, 'Q8 failed: the negative row in a multi-row update was not rejected.', 1;
END;

IF (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1) <> @Q8SourceBefore
   OR (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 3 AND EquipmentID = 1) <> @Q8DestinationBefore
   OR (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q8HistoryBefore
BEGIN
    ;THROW 51009, 'Q8 failed: the rejected multi-row UPDATE partially changed data or history.', 1;
END;
PRINT 'PASS: Q8 rejects the whole multi-row UPDATE when any resulting quantity is negative.';
GO

/* Q9: A mixed delete set must be rejected in full if one selected row has stock. */
DECLARE @Q9MixedDeleteError int = 0;
BEGIN TRY
    DELETE FROM dbo.Inventory
    WHERE (StoreID = 1 AND EquipmentID = 1)  -- positive stock
       OR (StoreID = 2 AND EquipmentID = 8); -- zero stock
END TRY
BEGIN CATCH
    SET @Q9MixedDeleteError = ERROR_NUMBER();
END CATCH;

IF @Q9MixedDeleteError <> 50032
BEGIN
    ;THROW 51010, 'Q9 failed: the mixed delete set was not rejected.', 1;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1)
   OR NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 2 AND EquipmentID = 8)
BEGIN
    ;THROW 51011, 'Q9 failed: the rejected mixed delete removed one or more selected rows.', 1;
END;
PRINT 'PASS: Q9 rejects the entire delete set when any selected row has positive stock.';

/* Q9: A zero-stock row can be deleted. */
DELETE FROM dbo.Inventory
WHERE StoreID = 2 AND EquipmentID = 8;

IF EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 2 AND EquipmentID = 8)
BEGIN
    ;THROW 51012, 'Q9 failed: the zero-stock inventory row was not deleted.', 1;
END;
PRINT 'PASS: Q9 allows deletion when the selected row has zero stock.';
GO

/* Q10: A valid transfer of 50 units must update both stores, add one transfer,
        and create two StockHistory rows through the Q8 trigger. */
DECLARE @Q10SourceBefore int;
DECLARE @Q10DestinationBefore int;
DECLARE @Q10TransfersBefore int;
DECLARE @Q10HistoryBefore int;

SELECT @Q10SourceBefore = Quantity
FROM dbo.Inventory
WHERE StoreID = 1 AND EquipmentID = 1;

SELECT @Q10DestinationBefore = Quantity
FROM dbo.Inventory
WHERE StoreID = 3 AND EquipmentID = 1;

SELECT @Q10TransfersBefore = COUNT(*)
FROM dbo.Transfers;

SELECT @Q10HistoryBefore = COUNT(*)
FROM dbo.StockHistory;

EXEC dbo.usp_TransferStock
    @EquipmentID = 1,
    @SourceStoreID = 1,
    @DestinationStoreID = 3,
    @Quantity = 50;

IF (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1) <> @Q10SourceBefore - 50
   OR (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 3 AND EquipmentID = 1) <> @Q10DestinationBefore + 50
BEGIN
    ;THROW 51013, 'Q10 failed: source and destination quantities are incorrect after transfer.', 1;
END;

IF (SELECT COUNT(*) FROM dbo.Transfers) <> @Q10TransfersBefore + 1
BEGIN
    ;THROW 51014, 'Q10 failed: exactly one transfer record should be inserted.', 1;
END;

IF (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q10HistoryBefore + 2
BEGIN
    ;THROW 51015, 'Q10/Q8 failed: the two inventory updates should create two history rows.', 1;
END;
PRINT 'PASS: Q10 completes the transfer and records both inventory changes.';
GO

/* Q10 validation: source and destination must be different. */
DECLARE @Q10SameStoreError int = 0;
BEGIN TRY
    EXEC dbo.usp_TransferStock 1, 1, 1, 5;
END TRY
BEGIN CATCH
    SET @Q10SameStoreError = ERROR_NUMBER();
END CATCH;
IF @Q10SameStoreError <> 50011
BEGIN
    ;THROW 51016, 'Q10 failed: a same-store transfer was not rejected.', 1;
END;
PRINT 'PASS: Q10 rejects identical source and destination stores.';
GO

/* Q10 validation: quantity must be positive. */
DECLARE @Q10ZeroQuantityError int = 0;
BEGIN TRY
    EXEC dbo.usp_TransferStock 1, 1, 3, 0;
END TRY
BEGIN CATCH
    SET @Q10ZeroQuantityError = ERROR_NUMBER();
END CATCH;
IF @Q10ZeroQuantityError <> 50012
BEGIN
    ;THROW 51017, 'Q10 failed: a zero transfer quantity was not rejected.', 1;
END;
PRINT 'PASS: Q10 rejects a non-positive transfer quantity.';
GO

/* Q10 validation: source stock must be sufficient. */
DECLARE @Q10InsufficientStockError int = 0;
BEGIN TRY
    EXEC dbo.usp_TransferStock 1, 1, 3, 999999;
END TRY
BEGIN CATCH
    SET @Q10InsufficientStockError = ERROR_NUMBER();
END CATCH;
IF @Q10InsufficientStockError <> 50014
BEGIN
    ;THROW 51018, 'Q10 failed: insufficient source stock was not rejected.', 1;
END;
PRINT 'PASS: Q10 rejects transfers larger than available source stock.';
GO

/* Q10 validation: destination inventory row must exist.
   Q9 deleted Store 2 / Equipment 8 above; Store 1 / Equipment 8 still exists. */
DECLARE @Q10MissingDestinationError int = 0;
BEGIN TRY
    EXEC dbo.usp_TransferStock 8, 1, 2, 1;
END TRY
BEGIN CATCH
    SET @Q10MissingDestinationError = ERROR_NUMBER();
END CATCH;
IF @Q10MissingDestinationError <> 50013
BEGIN
    ;THROW 51019, 'Q10 failed: a missing destination inventory row was not rejected.', 1;
END;
PRINT 'PASS: Q10 rejects a transfer when either inventory row is missing.';
GO

/* Q10 rollback test: deliberately fail the Transfers INSERT after both stock
   rows have been updated. The procedure must roll back both updates and the
   two Q8 history rows. This temporary trigger is dropped immediately after. */
IF OBJECT_ID(N'dbo.trg_Test_ForceTransferFailure', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_Test_ForceTransferFailure;
GO

CREATE TRIGGER dbo.trg_Test_ForceTransferFailure
ON dbo.Transfers
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    ;THROW 51090, 'Intentional smoke-test failure to verify Q10 rollback.', 1;
END;
GO

DECLARE @RollbackSourceBefore int;
DECLARE @RollbackDestinationBefore int;
DECLARE @RollbackTransfersBefore int;
DECLARE @RollbackHistoryBefore int;
DECLARE @RollbackError int = 0;

SELECT @RollbackSourceBefore = Quantity
FROM dbo.Inventory
WHERE StoreID = 1 AND EquipmentID = 1;

SELECT @RollbackDestinationBefore = Quantity
FROM dbo.Inventory
WHERE StoreID = 3 AND EquipmentID = 1;

SELECT @RollbackTransfersBefore = COUNT(*)
FROM dbo.Transfers;

SELECT @RollbackHistoryBefore = COUNT(*)
FROM dbo.StockHistory;

BEGIN TRY
    EXEC dbo.usp_TransferStock 1, 1, 3, 5;
END TRY
BEGIN CATCH
    SET @RollbackError = ERROR_NUMBER();
END CATCH;

DROP TRIGGER dbo.trg_Test_ForceTransferFailure;

IF @RollbackError <> 51090
BEGIN
    ;THROW 51020, 'Q10 rollback test failed: the intentional transfer-insert error was not received.', 1;
END;

IF (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1) <> @RollbackSourceBefore
   OR (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 3 AND EquipmentID = 1) <> @RollbackDestinationBefore
   OR (SELECT COUNT(*) FROM dbo.Transfers) <> @RollbackTransfersBefore
   OR (SELECT COUNT(*) FROM dbo.StockHistory) <> @RollbackHistoryBefore
BEGIN
    ;THROW 51021, 'Q10 rollback test failed: inventory, transfer, or history data was not fully rolled back.', 1;
END;
PRINT 'PASS: Q10 rolls back both stock updates, the transfer insert, and Q8 history rows after a downstream failure.';
GO

/* Final inspection results. */
SELECT * FROM dbo.Inventory ORDER BY StoreID, EquipmentID;
SELECT * FROM dbo.Transfers ORDER BY TransferID DESC;
SELECT * FROM dbo.StockHistory ORDER BY HistoryID DESC;
GO

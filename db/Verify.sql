-- One-use SSMS verification. Run the entire file in a new query window.
USE master;
GO
SET NOCOUNT ON;
BEGIN TRY
IF DB_ID(N'CampusQA_1214_B73D') IS NOT NULL THROW 51100,'Choose a fresh test database name throughout this file.',1;
EXEC(N'CREATE DATABASE [CampusQA_1214_B73D]');
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF OBJECT_ID(N''dbo.Stores'', N''U'') IS NULL
BEGIN
    CREATE TABLE dbo.Stores
    (
        StoreID int NOT NULL,
        StoreName varchar(80) NOT NULL,
        City varchar(40) NOT NULL,
        CONSTRAINT PK_Stores PRIMARY KEY (StoreID)
    );
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF OBJECT_ID(N''dbo.Equipment'', N''U'') IS NULL
BEGIN
    CREATE TABLE dbo.Equipment
    (
        EquipmentID int NOT NULL,
        EquipmentName varchar(80) NOT NULL,
        UnitCost decimal(10,2) NOT NULL,
        CONSTRAINT PK_Equipment PRIMARY KEY (EquipmentID),
        CONSTRAINT CK_Equipment_UnitCost_NonNegative CHECK (UnitCost >= 0)
    );
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF OBJECT_ID(N''dbo.Inventory'', N''U'') IS NULL
BEGIN
    CREATE TABLE dbo.Inventory
    (
        StoreID int NOT NULL,
        EquipmentID int NOT NULL,
        Quantity int NOT NULL,
        CONSTRAINT PK_Inventory PRIMARY KEY (StoreID, EquipmentID),
        CONSTRAINT FK_Inventory_Stores FOREIGN KEY (StoreID) REFERENCES dbo.Stores(StoreID),
        CONSTRAINT FK_Inventory_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID)
    );
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF OBJECT_ID(N''dbo.Transfers'', N''U'') IS NULL
BEGIN
    CREATE TABLE dbo.Transfers
    (
        TransferID int IDENTITY(1,1) NOT NULL,
        EquipmentID int NOT NULL,
        SourceStoreID int NOT NULL,
        DestinationStoreID int NOT NULL,
        Quantity int NOT NULL,
        CreatedAt datetime2(0) NOT NULL CONSTRAINT DF_Transfers_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT PK_Transfers PRIMARY KEY (TransferID),
        CONSTRAINT FK_Transfers_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID),
        CONSTRAINT FK_Transfers_SourceStore FOREIGN KEY (SourceStoreID) REFERENCES dbo.Stores(StoreID),
        CONSTRAINT FK_Transfers_DestinationStore FOREIGN KEY (DestinationStoreID) REFERENCES dbo.Stores(StoreID),
        CONSTRAINT CK_Transfers_PositiveQuantity CHECK (Quantity > 0),
        CONSTRAINT CK_Transfers_DifferentStores CHECK (SourceStoreID <> DestinationStoreID)
    );
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF OBJECT_ID(N''dbo.StockHistory'', N''U'') IS NULL
BEGIN
    CREATE TABLE dbo.StockHistory
    (
        HistoryID int IDENTITY(1,1) NOT NULL,
        StoreID int NOT NULL,
        EquipmentID int NOT NULL,
        OldQuantity int NOT NULL,
        NewQuantity int NOT NULL,
        ChangedAt datetime2(0) NOT NULL CONSTRAINT DF_StockHistory_ChangedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT PK_StockHistory PRIMARY KEY (HistoryID),
        CONSTRAINT FK_StockHistory_Stores FOREIGN KEY (StoreID) REFERENCES dbo.Stores(StoreID),
        CONSTRAINT FK_StockHistory_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID)
    );
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N''IX_Inventory_Equipment_Store'' AND object_id=OBJECT_ID(N''dbo.Inventory''))
    CREATE INDEX IX_Inventory_Equipment_Store ON dbo.Inventory(EquipmentID, StoreID) INCLUDE (Quantity);
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N''IX_Transfers_CreatedAt'' AND object_id=OBJECT_ID(N''dbo.Transfers''))
    CREATE INDEX IX_Transfers_CreatedAt ON dbo.Transfers(CreatedAt DESC);
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N''IX_StockHistory_ChangedAt'' AND object_id=OBJECT_ID(N''dbo.StockHistory''))
    CREATE INDEX IX_StockHistory_ChangedAt ON dbo.StockHistory(ChangedAt DESC);
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=1) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (1,''Main Campus Store'',''Cairo'');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=2) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (2,''Engineering Store'',''Giza'');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=3) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (3,''Science Store'',''Cairo'');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=4) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (4,''Medical Store'',''Alexandria'');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=5) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (5,''IT Store'',''Mansoura'');
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=1) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (1,''CAT6 Network Cable'',120.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=2) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (2,''Laboratory Kit'',850.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=3) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (3,''HDMI Cable'',90.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=4) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (4,''Classroom Projector'',12500.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=5) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (5,''Laptop'',28500.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=6) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (6,''Safety Kit'',450.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=7) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (7,''Wireless Router'',2400.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=8) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (8,''Microscope'',18500.00);
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Store 1 */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=1) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,1,100);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=2) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,2,25);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=3) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,3,80);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=4) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,4,2);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=5) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,5,3);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=6) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,6,30);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=7) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,7,5);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=1 AND EquipmentID=8) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (1,8,1);
/* Store 2: zero-stock microscope row is a Q9 deletion example. */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=1) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,1,70);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=2) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,2,15);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=3) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,3,40);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=4) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,4,1);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=5) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,5,2);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=6) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,6,20);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=7) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,7,3);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=2 AND EquipmentID=8) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (2,8,0);
/* Store 3: Q10 destination example. */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=1) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,1,50);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=2) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,2,10);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=3) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,3,25);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=4) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,4,1);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=5) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,5,1);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=6) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,6,15);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=7) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,7,2);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=3 AND EquipmentID=8) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (3,8,1);
/* Store 4 */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=1) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,1,30);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=2) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,2,8);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=3) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,3,20);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=4) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,4,1);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=5) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,5,1);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=6) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,6,10);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=7) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,7,1);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=4 AND EquipmentID=8) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (4,8,1);
/* Store 5 */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=1) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,1,90);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=2) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,2,18);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=3) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,3,60);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=4) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,4,1);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=5) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,5,2);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=6) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,6,25);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=7) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,7,4);
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID=5 AND EquipmentID=8) INSERT dbo.Inventory(StoreID, EquipmentID, Quantity) VALUES (5,8,1);
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Q3: Positive-stock equipment in store 1 but not positive-stock in store 2. */
SELECT EquipmentID
FROM dbo.Inventory
WHERE StoreID = 1 AND Quantity > 0
EXCEPT
SELECT EquipmentID
FROM dbo.Inventory
WHERE StoreID = 2 AND Quantity > 0;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Q4: Transfer view. Stores is joined twice with separate aliases. */
CREATE OR ALTER VIEW dbo.vw_TransfersAtLeast50
AS
    SELECT t.TransferID, e.EquipmentName,
           source_store.StoreName AS SourceStoreName,
           destination_store.StoreName AS DestinationStoreName,
           t.Quantity, t.CreatedAt
    FROM dbo.Transfers AS t
    JOIN dbo.Equipment AS e ON e.EquipmentID = t.EquipmentID
    JOIN dbo.Stores AS source_store ON source_store.StoreID = t.SourceStoreID
    JOIN dbo.Stores AS destination_store ON destination_store.StoreID = t.DestinationStoreID
    WHERE t.Quantity >= 50;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
SELECT * FROM dbo.vw_TransfersAtLeast50 ORDER BY TransferID DESC;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
SELECT s.StoreID, s.StoreName,
       dbo.fn_StoreInventoryValue(s.StoreID) AS TotalInventoryValue
FROM dbo.Stores AS s
ORDER BY s.StoreID;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
SELECT * FROM dbo.fn_EquipmentStockByStore(1) ORDER BY StoreName;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Q7: Add 1-5 cartons to an existing row. One carton (12 units) per WHILE iteration. */
CREATE OR ALTER PROCEDURE dbo.usp_AddCartons
    @StoreID int,
    @EquipmentID int,
    @CartonCount int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @CartonCount IS NULL OR @CartonCount NOT BETWEEN 1 AND 5
        BEGIN
            ;THROW 50021, ''Carton count must be between 1 and 5.'', 1;
        END;

        DECLARE @CurrentQuantity int;
        SELECT @CurrentQuantity = Quantity
        FROM dbo.Inventory WITH (UPDLOCK, HOLDLOCK)
        WHERE StoreID = @StoreID AND EquipmentID = @EquipmentID;

        IF @CurrentQuantity IS NULL
        BEGIN
            ;THROW 50022, ''Inventory record does not exist for this store and equipment.'', 1;
        END;

        DECLARE @Counter int = 1;
        WHILE @Counter <= @CartonCount
        BEGIN
            UPDATE dbo.Inventory
            SET Quantity = Quantity + 12
            WHERE StoreID = @StoreID AND EquipmentID = @EquipmentID;

            SET @Counter = @Counter + 1;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        /* XACT_STATE: 1 = committable, -1 = uncommittable, 0 = no active transaction. */
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Q10: Atomic stock transfer. Both inventory keys are locked in ascending StoreID order. */
CREATE OR ALTER PROCEDURE dbo.usp_TransferStock
    @EquipmentID int,
    @SourceStoreID int,
    @DestinationStoreID int,
    @Quantity int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @EquipmentID IS NULL OR @SourceStoreID IS NULL OR @DestinationStoreID IS NULL
        BEGIN
            ;THROW 50010, ''Equipment and store IDs are required.'', 1;
        END;

        IF @SourceStoreID = @DestinationStoreID
        BEGIN
            ;THROW 50011, ''Source and destination stores must be different.'', 1;
        END;

        IF @Quantity IS NULL OR @Quantity <= 0
        BEGIN
            ;THROW 50012, ''Quantity must be a positive number.'', 1;
        END;

        DECLARE @FirstStoreID int =
            CASE WHEN @SourceStoreID < @DestinationStoreID
                 THEN @SourceStoreID ELSE @DestinationStoreID END;
        DECLARE @SecondStoreID int =
            CASE WHEN @SourceStoreID < @DestinationStoreID
                 THEN @DestinationStoreID ELSE @SourceStoreID END;

        DECLARE @FirstQuantity int;
        DECLARE @SecondQuantity int;
        DECLARE @SourceQuantity int;

        /* UPDLOCK prevents another writer taking the same row for update.
           HOLDLOCK applies serializable semantics until this transaction ends. */
        SELECT @FirstQuantity = Quantity
        FROM dbo.Inventory WITH (UPDLOCK, HOLDLOCK)
        WHERE StoreID = @FirstStoreID AND EquipmentID = @EquipmentID;

        SELECT @SecondQuantity = Quantity
        FROM dbo.Inventory WITH (UPDLOCK, HOLDLOCK)
        WHERE StoreID = @SecondStoreID AND EquipmentID = @EquipmentID;

        IF @FirstQuantity IS NULL OR @SecondQuantity IS NULL
        BEGIN
            ;THROW 50013, ''Inventory records must exist in both stores.'', 1;
        END;

        SET @SourceQuantity =
            CASE WHEN @SourceStoreID = @FirstStoreID
                 THEN @FirstQuantity ELSE @SecondQuantity END;

        IF @SourceQuantity < @Quantity
        BEGIN
            ;THROW 50014, ''Insufficient stock in the source store.'', 1;
        END;

        UPDATE dbo.Inventory
        SET Quantity = Quantity - @Quantity
        WHERE StoreID = @SourceStoreID AND EquipmentID = @EquipmentID;

        UPDATE dbo.Inventory
        SET Quantity = Quantity + @Quantity
        WHERE StoreID = @DestinationStoreID AND EquipmentID = @EquipmentID;

        INSERT INTO dbo.Transfers(EquipmentID, SourceStoreID, DestinationStoreID, Quantity)
        VALUES (@EquipmentID, @SourceStoreID, @DestinationStoreID, @Quantity);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        /* Roll back either committable or uncommittable active transactions. */
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
        ;THROW 50031, ''Inventory quantity cannot be negative.'', 1;
    END;

    INSERT INTO dbo.StockHistory(StoreID, EquipmentID, OldQuantity, NewQuantity)
    SELECT i.StoreID, i.EquipmentID, d.Quantity, i.Quantity
    FROM inserted AS i
    INNER JOIN deleted AS d
        ON d.StoreID = i.StoreID
       AND d.EquipmentID = i.EquipmentID
    WHERE i.Quantity <> d.Quantity;
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
        ;THROW 50032, ''Cannot delete inventory rows with positive quantity.'', 1;
    END;

    DELETE inventory_row
    FROM dbo.Inventory AS inventory_row
    INNER JOIN deleted AS selected_row
        ON selected_row.StoreID = inventory_row.StoreID
       AND selected_row.EquipmentID = inventory_row.EquipmentID;
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Q1: Group inventory by store; keep stores with total value > 10000. */
SELECT s.StoreID, s.StoreName,
       SUM(i.Quantity) AS TotalUnits,
       SUM(CAST(i.Quantity AS decimal(18,2)) * e.UnitCost) AS TotalInventoryValue
INTO #q1 FROM dbo.Stores AS s
JOIN dbo.Inventory AS i ON i.StoreID = s.StoreID
JOIN dbo.Equipment AS e ON e.EquipmentID = i.EquipmentID
GROUP BY s.StoreID, s.StoreName
HAVING SUM(CAST(i.Quantity AS decimal(18,2)) * e.UnitCost) > 10000
ORDER BY TotalInventoryValue DESC;

IF (SELECT COUNT(*) FROM #q1) <> 5 OR EXISTS
(SELECT * FROM (VALUES (1,246,194950),(2,151,110450),(3,105,87800),(4,72,78600),(5,201,140350)) expected(StoreID,TotalUnits,TotalInventoryValue) EXCEPT SELECT StoreID,TotalUnits,TotalInventoryValue FROM #q1)
 THROW 51101, ''Q1 result mismatch'', 1;
PRINT ''PASS: Q1 matched all 5 expected rows.'';

/* Q2: Below the average quantity for the same equipment across stores. */
SELECT i.StoreID, i.EquipmentID, i.Quantity
INTO #q2 FROM dbo.Inventory AS i
WHERE i.Quantity <
(
    SELECT AVG(CAST(i2.Quantity AS decimal(18,2)))
    FROM dbo.Inventory AS i2
    WHERE i2.EquipmentID = i.EquipmentID
)
ORDER BY i.EquipmentID, i.StoreID;

IF (SELECT COUNT(*) FROM #q2) <> 19 OR EXISTS
(SELECT * FROM (VALUES (2,2,15),(2,3,40),(2,4,1),(2,8,0),(3,1,50),(3,2,10),(3,3,25),(3,4,1),(3,5,1),(3,6,15),(3,7,2),(4,1,30),(4,2,8),(4,3,20),(4,4,1),(4,5,1),(4,6,10),(4,7,1),(5,4,1)) expected(StoreID,EquipmentID,Quantity) EXCEPT SELECT StoreID,EquipmentID,Quantity FROM #q2)
 THROW 51102, ''Q2 result mismatch'', 1;
PRINT ''PASS: Q2 matched all 19 expected rows.'';

/* Q3: Positive-stock equipment in store 1 but not positive-stock in store 2. */
SELECT EquipmentID
INTO #q3 FROM dbo.Inventory
WHERE StoreID = 1 AND Quantity > 0
EXCEPT
SELECT EquipmentID
FROM dbo.Inventory
WHERE StoreID = 2 AND Quantity > 0;

IF (SELECT COUNT(*) FROM #q3) <> 1 OR EXISTS
(SELECT * FROM (VALUES (8)) expected(EquipmentID) EXCEPT SELECT EquipmentID FROM #q3)
 THROW 51103, ''Q3 result mismatch'', 1;
PRINT ''PASS: Q3 matched all 1 expected rows.'';

BEGIN TRANSACTION;
INSERT dbo.Transfers(EquipmentID,SourceStoreID,DestinationStoreID,Quantity) VALUES(1,1,3,49),(1,1,3,50);
IF (SELECT COUNT(*) FROM dbo.vw_TransfersAtLeast50)<>1 OR NOT EXISTS
(SELECT 1 FROM dbo.vw_TransfersAtLeast50 WHERE Quantity=50 AND EquipmentName=''CAT6 Network Cable'' AND SourceStoreName=''Main Campus Store'' AND DestinationStoreName=''Science Store'')
 THROW 51104,''Q4 view mismatch'',1;
ROLLBACK;
PRINT ''PASS: Q4 excludes 49 and includes 50 with correct names.'';
IF EXISTS(SELECT 1 FROM #q1 WHERE dbo.fn_StoreInventoryValue(StoreID)<>TotalInventoryValue OR dbo.fn_StoreInventoryValue(StoreID) IS NULL)
 OR ISNULL(dbo.fn_StoreInventoryValue(999),-1)<>0 THROW 51105,''Q5 value mismatch'',1;
PRINT ''PASS: Q5 all five totals and missing store.'';
IF (SELECT COUNT(*) FROM dbo.fn_EquipmentStockByStore(8))<>4 OR EXISTS
(SELECT StoreName,1 FROM dbo.Stores WHERE StoreID<>2 EXCEPT SELECT StoreName,Quantity FROM dbo.fn_EquipmentStockByStore(8))
 THROW 51106,''Q6 stock mismatch'',1;
PRINT ''PASS: Q6 four stores with positive microscope stock.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
SET NOCOUNT ON;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Verify required demo records exist. Reset the two Q10 test balances. */
IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1)
BEGIN
    ;THROW 51000, ''Smoke-test setup failed: Store 1 / Equipment 1 inventory row is missing.'', 1;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 3 AND EquipmentID = 1)
BEGIN
    ;THROW 51000, ''Smoke-test setup failed: Store 3 / Equipment 1 inventory row is missing.'', 1;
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
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51001, ''Q7 failed: two cartons must add exactly 24 units.'', 1;
END;

IF (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q7BeforeHistoryCount + 2
BEGIN
    ;THROW 51002, ''Q7/Q8 failed: two WHILE iterations should create two StockHistory rows.'', 1;
END;
PRINT ''PASS: Q7 adds 12 units per carton and Q8 records each iteration.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51003, ''Q7 failed: a missing carton count was not rejected as expected.'', 1;
END;
PRINT ''PASS: Q7 rejects a missing carton count.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51004, ''Q7 failed: a missing inventory row was not rejected as expected.'', 1;
END;
PRINT ''PASS: Q7 rejects a missing inventory row.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51005, ''Q7 failed: a carton count of six was not rejected.'', 1;
END;
PRINT ''PASS: Q7 rejects carton counts outside 1–5.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51006, ''Q8 failed: the valid quantity update did not persist.'', 1;
END;

IF (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q8BeforeHistoryCount + 1
BEGIN
    ;THROW 51007, ''Q8 failed: the valid quantity update did not create exactly one history row.'', 1;
END;
PRINT ''PASS: Q8 records a valid quantity change.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51008, ''Q8 failed: the negative row in a multi-row update was not rejected.'', 1;
END;

IF (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1) <> @Q8SourceBefore
   OR (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 3 AND EquipmentID = 1) <> @Q8DestinationBefore
   OR (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q8HistoryBefore
BEGIN
    ;THROW 51009, ''Q8 failed: the rejected multi-row UPDATE partially changed data or history.'', 1;
END;
PRINT ''PASS: Q8 rejects the whole multi-row UPDATE when any resulting quantity is negative.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51010, ''Q9 failed: the mixed delete set was not rejected.'', 1;
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1)
   OR NOT EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 2 AND EquipmentID = 8)
BEGIN
    ;THROW 51011, ''Q9 failed: the rejected mixed delete removed one or more selected rows.'', 1;
END;
PRINT ''PASS: Q9 rejects the entire delete set when any selected row has positive stock.'';

/* Q9: A zero-stock row can be deleted. */
DELETE FROM dbo.Inventory
WHERE StoreID = 2 AND EquipmentID = 8;

IF EXISTS (SELECT 1 FROM dbo.Inventory WHERE StoreID = 2 AND EquipmentID = 8)
BEGIN
    ;THROW 51012, ''Q9 failed: the zero-stock inventory row was not deleted.'', 1;
END;
PRINT ''PASS: Q9 allows deletion when the selected row has zero stock.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51013, ''Q10 failed: source and destination quantities are incorrect after transfer.'', 1;
END;

IF (SELECT COUNT(*) FROM dbo.Transfers) <> @Q10TransfersBefore + 1
BEGIN
    ;THROW 51014, ''Q10 failed: exactly one transfer record should be inserted.'', 1;
END;

IF (SELECT COUNT(*) FROM dbo.StockHistory) <> @Q10HistoryBefore + 2
BEGIN
    ;THROW 51015, ''Q10/Q8 failed: the two inventory updates should create two history rows.'', 1;
END;
PRINT ''PASS: Q10 completes the transfer and records both inventory changes.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51016, ''Q10 failed: a same-store transfer was not rejected.'', 1;
END;
PRINT ''PASS: Q10 rejects identical source and destination stores.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51017, ''Q10 failed: a zero transfer quantity was not rejected.'', 1;
END;
PRINT ''PASS: Q10 rejects a non-positive transfer quantity.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51018, ''Q10 failed: insufficient source stock was not rejected.'', 1;
END;
PRINT ''PASS: Q10 rejects transfers larger than available source stock.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51019, ''Q10 failed: a missing destination inventory row was not rejected.'', 1;
END;
PRINT ''PASS: Q10 rejects a transfer when either inventory row is missing.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Q10 rollback test: deliberately fail the Transfers INSERT after both stock
   rows have been updated. The procedure must roll back both updates and the
   two Q8 history rows. This temporary trigger is dropped immediately after. */
IF OBJECT_ID(N''dbo.trg_Test_ForceTransferFailure'', N''TR'') IS NOT NULL
    DROP TRIGGER dbo.trg_Test_ForceTransferFailure;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
CREATE TRIGGER dbo.trg_Test_ForceTransferFailure
ON dbo.Transfers
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    ;THROW 51090, ''Intentional smoke-test failure to verify Q10 rollback.'', 1;
END;
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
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
    ;THROW 51020, ''Q10 rollback test failed: the intentional transfer-insert error was not received.'', 1;
END;

IF (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 1 AND EquipmentID = 1) <> @RollbackSourceBefore
   OR (SELECT Quantity FROM dbo.Inventory WHERE StoreID = 3 AND EquipmentID = 1) <> @RollbackDestinationBefore
   OR (SELECT COUNT(*) FROM dbo.Transfers) <> @RollbackTransfersBefore
   OR (SELECT COUNT(*) FROM dbo.StockHistory) <> @RollbackHistoryBefore
BEGIN
    ;THROW 51021, ''Q10 rollback test failed: inventory, transfer, or history data was not fully rolled back.'', 1;
END;
PRINT ''PASS: Q10 rolls back both stock updates, the transfer insert, and Q8 history rows after a downstream failure.'';
';
EXEC [CampusQA_1214_B73D].sys.sp_executesql N'
/* Final inspection results. */
SELECT * FROM dbo.Inventory ORDER BY StoreID, EquipmentID;
SELECT * FROM dbo.Transfers ORDER BY TransferID DESC;
SELECT * FROM dbo.StockHistory ORDER BY HistoryID DESC;
';

EXEC [CampusQA_1214_B73D].sys.sp_executesql N'SELECT DB_NAME() AS TestDatabase, @@VERSION AS Engine, (SELECT COUNT(*) FROM dbo.Inventory) AS InventoryRows,(SELECT COUNT(*) FROM dbo.Transfers) AS Transfers,(SELECT COUNT(*) FROM dbo.StockHistory) AS HistoryRows;';
PRINT 'COMPLETE: Q1-Q10 passed.';
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO

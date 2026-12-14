USE CampusEquipmentDB;
GO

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
            ;THROW 50021, 'Carton count must be between 1 and 5.', 1;
        END;

        DECLARE @CurrentQuantity int;
        SELECT @CurrentQuantity = Quantity
        FROM dbo.Inventory WITH (UPDLOCK, HOLDLOCK)
        WHERE StoreID = @StoreID AND EquipmentID = @EquipmentID;

        IF @CurrentQuantity IS NULL
        BEGIN
            ;THROW 50022, 'Inventory record does not exist for this store and equipment.', 1;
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
GO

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
            ;THROW 50010, 'Equipment and store IDs are required.', 1;
        END;

        IF @SourceStoreID = @DestinationStoreID
        BEGIN
            ;THROW 50011, 'Source and destination stores must be different.', 1;
        END;

        IF @Quantity IS NULL OR @Quantity <= 0
        BEGIN
            ;THROW 50012, 'Quantity must be a positive number.', 1;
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
            ;THROW 50013, 'Inventory records must exist in both stores.', 1;
        END;

        SET @SourceQuantity =
            CASE WHEN @SourceStoreID = @FirstStoreID
                 THEN @FirstQuantity ELSE @SecondQuantity END;

        IF @SourceQuantity < @Quantity
        BEGIN
            ;THROW 50014, 'Insufficient stock in the source store.', 1;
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
GO

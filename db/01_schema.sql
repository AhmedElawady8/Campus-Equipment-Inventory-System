/* Core schema follows the supplied assignment. CreatedAt/ChangedAt are dashboard/audit extensions. */
USE CampusEquipmentDB;
GO

IF OBJECT_ID(N'dbo.Stores', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Stores
    (
        StoreID int NOT NULL,
        StoreName varchar(80) NOT NULL,
        City varchar(40) NOT NULL,
        CONSTRAINT PK_Stores PRIMARY KEY (StoreID)
    );
END;
GO

IF OBJECT_ID(N'dbo.Equipment', N'U') IS NULL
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
GO

IF OBJECT_ID(N'dbo.Inventory', N'U') IS NULL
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
GO

IF OBJECT_ID(N'dbo.Transfers', N'U') IS NULL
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
GO

IF OBJECT_ID(N'dbo.StockHistory', N'U') IS NULL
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
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_Inventory_Equipment_Store' AND object_id=OBJECT_ID(N'dbo.Inventory'))
    CREATE INDEX IX_Inventory_Equipment_Store ON dbo.Inventory(EquipmentID, StoreID) INCLUDE (Quantity);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_Transfers_CreatedAt' AND object_id=OBJECT_ID(N'dbo.Transfers'))
    CREATE INDEX IX_Transfers_CreatedAt ON dbo.Transfers(CreatedAt DESC);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name=N'IX_StockHistory_ChangedAt' AND object_id=OBJECT_ID(N'dbo.StockHistory'))
    CREATE INDEX IX_StockHistory_ChangedAt ON dbo.StockHistory(ChangedAt DESC);
GO

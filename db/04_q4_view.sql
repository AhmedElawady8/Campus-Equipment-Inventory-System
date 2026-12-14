USE CampusEquipmentDB;
GO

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
GO

SELECT * FROM dbo.vw_TransfersAtLeast50 ORDER BY TransferID DESC;
GO

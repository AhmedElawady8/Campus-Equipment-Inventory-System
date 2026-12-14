/* Repeatable demo data. IDs are fixed for the assignment examples. */
USE CampusEquipmentDB;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=1) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (1,'Main Campus Store','Cairo');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=2) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (2,'Engineering Store','Giza');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=3) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (3,'Science Store','Cairo');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=4) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (4,'Medical Store','Alexandria');
IF NOT EXISTS (SELECT 1 FROM dbo.Stores WHERE StoreID=5) INSERT dbo.Stores(StoreID, StoreName, City) VALUES (5,'IT Store','Mansoura');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=1) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (1,'CAT6 Network Cable',120.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=2) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (2,'Laboratory Kit',850.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=3) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (3,'HDMI Cable',90.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=4) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (4,'Classroom Projector',12500.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=5) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (5,'Laptop',28500.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=6) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (6,'Safety Kit',450.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=7) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (7,'Wireless Router',2400.00);
IF NOT EXISTS (SELECT 1 FROM dbo.Equipment WHERE EquipmentID=8) INSERT dbo.Equipment(EquipmentID, EquipmentName, UnitCost) VALUES (8,'Microscope',18500.00);
GO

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
GO

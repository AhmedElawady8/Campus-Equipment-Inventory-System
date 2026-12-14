/* Run with an account allowed to create databases. */
IF DB_ID(N'CampusEquipmentDB') IS NULL
BEGIN
    CREATE DATABASE CampusEquipmentDB;
END;
GO
USE CampusEquipmentDB;
GO

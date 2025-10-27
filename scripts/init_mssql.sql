-- Création d'une base DataWarehouse simple et d'une table d'exemple
SET NOCOUNT ON;

IF DB_ID('DW') IS NULL
BEGIN
    CREATE DATABASE DW;
END
GO

USE DW;

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'dw')
    EXEC('CREATE SCHEMA dw');

IF OBJECT_ID('dw.dim_customer','U') IS NULL
BEGIN
    CREATE TABLE dw.dim_customer (
        customer_id INT IDENTITY(1,1) PRIMARY KEY,
        name NVARCHAR(200),
        country NVARCHAR(100)
    );
END
GO

IF OBJECT_ID('dw.fact_sales','U') IS NULL
BEGIN
    CREATE TABLE dw.fact_sales (
        sale_id INT IDENTITY(1,1) PRIMARY KEY,
        customer_id INT,
        amount DECIMAL(18,2),
        sale_date DATE
    );
END
GO

-- Insert sample data
INSERT INTO dw.dim_customer (name, country) VALUES ('Alice','France'), ('Bob','USA');
INSERT INTO dw.fact_sales (customer_id, amount, sale_date) VALUES (1, 123.45, GETDATE()), (2, 67.89, GETDATE());
GO

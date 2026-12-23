USE EticaretOneriDB;
GO

-- Örnek INSERT: Geçici bir test ürünü ekleme
INSERT INTO dbo.Products (CategoryID, ProductName, Brand, Price, StockQuantity, Description, IsFeatured)
VALUES (4, N'Test Kablosuz Mouse', N'DemoBrand', 950.00, 12, N'Temel CRUD komutlarını göstermek için geçici ürün.', 0);

DECLARE @TempProductID INT = SCOPE_IDENTITY();

SELECT ProductID, ProductName, Price, StockQuantity
FROM dbo.Products
WHERE ProductID = @TempProductID;

-- Örnek UPDATE: Eklenen ürünün fiyatını ve stoğunu güncelleme
UPDATE dbo.Products
SET Price = 1050.00,
    StockQuantity = 20
WHERE ProductID = @TempProductID;

SELECT ProductID, ProductName, Price, StockQuantity
FROM dbo.Products
WHERE ProductID = @TempProductID;

-- Örnek DELETE: Geçici test ürününü temizleme
DELETE FROM dbo.Products
WHERE ProductID = @TempProductID;

SELECT COUNT(*) AS RemainingTempCount
FROM dbo.Products
WHERE ProductID = @TempProductID;
GO

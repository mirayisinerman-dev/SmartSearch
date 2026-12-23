USE EticaretOneriDB;
GO

-- TEST 1: Stored Procedure + Trigger + Transaction COMMIT (İşlem Öncesi ve Sonrası)
PRINT '--- TEST 1: BASARILI SIPARIS (COMMIT) ---';

SELECT ProductID, ProductName, Price, StockQuantity
FROM dbo.Products
WHERE ProductID IN (1, 12);

DECLARE @T1OrderNo VARCHAR(30), @T1OrderId INT, @T1Total DECIMAL(12,2);

EXEC dbo.sp_CreateOrder
    @FullName = N'Deniz Arslan',
    @Email = N'  Deniz.Arslan@Example.com  ',
    @Address = N'Nilüfer, Bursa',
    @ItemsJson = N'[{"productId": 1, "quantity": 1}, {"productId": 12, "quantity": 2}]',
    @OrderNumber = @T1OrderNo OUTPUT,
    @OrderID = @T1OrderId OUTPUT,
    @TotalAmount = @T1Total OUTPUT;

-- İşlem sonrası stok, sipariş ve sipariş kalemleri kontrolü
SELECT ProductID, ProductName, Price, StockQuantity
FROM dbo.Products
WHERE ProductID IN (1, 12);

SELECT o.OrderID, o.OrderNumber, c.CustomerID, c.Email, o.Status, o.TotalAmount
FROM dbo.Orders o
INNER JOIN dbo.Customers c ON o.CustomerID = c.CustomerID
WHERE o.OrderNumber = @T1OrderNo;

SELECT oi.OrderItemID, oi.ProductID, p.ProductName, oi.Quantity, oi.UnitPrice, (oi.Quantity * oi.UnitPrice) AS LineTotal
FROM dbo.OrderItems oi
INNER JOIN dbo.Products p ON oi.ProductID = p.ProductID
WHERE oi.OrderID = @T1OrderId;
GO


-- TEST 2: Aynı E-posta İle İkinci Sipariş (Mevcut CustomerID Kullanımı)
PRINT '--- TEST 2: AYNI E-POSTA ILE IKINCI SIPARIS ---';

SELECT CustomerID, FullName, Email
FROM dbo.Customers
WHERE Email = N'deniz.arslan@example.com';

DECLARE @T2OrderNo VARCHAR(30), @T2OrderId INT, @T2Total DECIMAL(12,2);

EXEC dbo.sp_CreateOrder
    @FullName = N'Deniz Arslan',
    @Email = N'DENIZ.ARSLAN@EXAMPLE.COM',
    @Address = N'Osmangazi, Bursa',
    @ItemsJson = N'[{"productId": 15, "quantity": 1}]',
    @OrderNumber = @T2OrderNo OUTPUT,
    @OrderID = @T2OrderId OUTPUT,
    @TotalAmount = @T2Total OUTPUT;

-- Müşteri sayısı 1 kalmalı, iki sipariş aynı CustomerID'ye bağlı olmalıdır.
SELECT CustomerID, FullName, Email, Address
FROM dbo.Customers
WHERE Email = N'deniz.arslan@example.com';

SELECT o.OrderID, o.OrderNumber, o.CustomerID, o.TotalAmount
FROM dbo.Orders o
INNER JOIN dbo.Customers c ON o.CustomerID = c.CustomerID
WHERE c.Email = N'deniz.arslan@example.com'
ORDER BY o.OrderID;
GO


-- TEST 3: Ürün Fiyatı Sonradan Değiştiğinde Geçmiş Siparişin Korunması
PRINT '--- TEST 3: FIYAT DEGISIKLIGINDE GECMIS SIPARIS KORUNMASI ---';

DECLARE @OldPrice DECIMAL(12,2);
SELECT @OldPrice = Price FROM dbo.Products WHERE ProductID = 15;

UPDATE dbo.Products
SET Price = @OldPrice + 1000.00
WHERE ProductID = 15;

-- Güncel ürün fiyatı artarken geçmiş siparişin UnitPrice ve TotalAmount değeri değişmez.
SELECT ProductID, ProductName, Price AS CurrentProductPrice
FROM dbo.Products
WHERE ProductID = 15;

SELECT TOP 1
    o.OrderNumber,
    oi.ProductID,
    oi.Quantity,
    oi.UnitPrice AS OrderSnapshotUnitPrice,
    o.TotalAmount AS OrderTotalAmount
FROM dbo.Orders o
INNER JOIN dbo.OrderItems oi ON o.OrderID = oi.OrderID
WHERE oi.ProductID = 15
ORDER BY o.OrderID DESC;

-- Test sonrası ürün fiyatını eski haline döndür
UPDATE dbo.Products SET Price = @OldPrice WHERE ProductID = 15;
GO


-- TEST 4: Yetersiz Stok Durumunda Tam ROLLBACK
PRINT '--- TEST 4: YETERSIZ STOK ROLLBACK ---';

SELECT COUNT(*) AS OrderCountBefore FROM dbo.Orders;
SELECT ProductID, ProductName, StockQuantity FROM dbo.Products WHERE ProductID = 7;

DECLARE @T4OrderNo VARCHAR(30), @T4OrderId INT, @T4Total DECIMAL(12,2);

BEGIN TRY
    EXEC dbo.sp_CreateOrder
        @FullName = N'Stok Yetersiz Müşteri',
        @Email = N'yetersiz.stok@example.com',
        @Address = N'Keçiören, Ankara',
        @ItemsJson = N'[{"productId": 7, "quantity": 500}]',
        @OrderNumber = @T4OrderNo OUTPUT,
        @OrderID = @T4OrderId OUTPUT,
        @TotalAmount = @T4Total OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS CaughtErrorNo, ERROR_MESSAGE() AS CaughtErrorMessage;
END CATCH;

SELECT COUNT(*) AS OrderCountAfter FROM dbo.Orders;
SELECT ProductID, ProductName, StockQuantity FROM dbo.Products WHERE ProductID = 7;
SELECT COUNT(*) AS CustomerCreatedCount FROM dbo.Customers WHERE Email = N'yetersiz.stok@example.com';
GO


-- TEST 5: Geçersiz Ürün ID Durumunda Tam ROLLBACK
PRINT '--- TEST 5: GECERSIZ URUN ID ROLLBACK ---';

SELECT COUNT(*) AS OrderCountBefore FROM dbo.Orders;

DECLARE @T5OrderNo VARCHAR(30), @T5OrderId INT, @T5Total DECIMAL(12,2);

BEGIN TRY
    EXEC dbo.sp_CreateOrder
        @FullName = N'Geçersiz Ürün Müşteri',
        @Email = N'gecersiz.urun@example.com',
        @Address = N'Muratpaşa, Antalya',
        @ItemsJson = N'[{"productId": 9999, "quantity": 1}]',
        @OrderNumber = @T5OrderNo OUTPUT,
        @OrderID = @T5OrderId OUTPUT,
        @TotalAmount = @T5Total OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS CaughtErrorNo, ERROR_MESSAGE() AS CaughtErrorMessage;
END CATCH;

SELECT COUNT(*) AS OrderCountAfter FROM dbo.Orders;
GO


-- TEST 6: Trigger Çok Satırlı INSERT Testi (Aynı Ürün İki Ayrı Satırda + Farklı Ürün)
PRINT '--- TEST 6: TRIGGER COK SATIRLI INSERT ---';

SELECT ProductID, ProductName, StockQuantity
FROM dbo.Products
WHERE ProductID IN (11, 13);

DECLARE @T6OrderNo VARCHAR(30), @T6OrderId INT, @T6Total DECIMAL(12,2);

-- ProductID=11 iki ayrı satırda (1 + 2 = toplam 3 adet), ProductID=13 tek satırda (2 adet)
EXEC dbo.sp_CreateOrder
    @FullName = N'Çoklu Satır Testi',
    @Email = N'coklu.satir@example.com',
    @Address = N'Tepebaşı, Eskişehir',
    @ItemsJson = N'[{"productId": 11, "quantity": 1}, {"productId": 11, "quantity": 2}, {"productId": 13, "quantity": 2}]',
    @OrderNumber = @T6OrderNo OUTPUT,
    @OrderID = @T6OrderId OUTPUT,
    @TotalAmount = @T6Total OUTPUT;

-- ProductID=11 stoğu tam 3, ProductID=13 stoğu tam 2 azalmış olmalıdır (tek seferde, çift düşüm yok).
SELECT ProductID, ProductName, StockQuantity
FROM dbo.Products
WHERE ProductID IN (11, 13);

SELECT oi.OrderItemID, oi.ProductID, oi.Quantity, oi.UnitPrice
FROM dbo.OrderItems oi
WHERE oi.OrderID = @T6OrderId;
GO

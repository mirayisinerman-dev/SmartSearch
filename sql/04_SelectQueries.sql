USE EticaretOneriDB;
GO

-- 1. Tüm ürünleri kategori adıyla birlikte listeleme
SELECT
    p.ProductID,
    c.CategoryName,
    p.Brand,
    p.ProductName,
    p.Price,
    p.StockQuantity,
    p.IsFeatured
FROM dbo.Products p
INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
ORDER BY p.Price ASC;
GO

-- 2. Bütçe ve kullanım amacına göre örnek ürün öneri sorgusu (Örnek: 20.000 TL bütçe, Oyun)
DECLARE @MinBudget DECIMAL(12,2) = 0;
DECLARE @MaxBudget DECIMAL(12,2) = 20000;
DECLARE @PurposeName NVARCHAR(100) = N'Oyun';

SELECT
    p.ProductID,
    c.CategoryName,
    p.ProductName,
    p.Price,
    p.StockQuantity,
    pup.SuitabilityScore,
    pup.RecommendationNote
FROM dbo.Products p
INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
INNER JOIN dbo.ProductUsagePurposes pup ON p.ProductID = pup.ProductID
INNER JOIN dbo.UsagePurposes up ON pup.PurposeID = up.PurposeID
WHERE up.PurposeName = @PurposeName
  AND p.Price BETWEEN @MinBudget AND @MaxBudget
  AND p.StockQuantity > 0
ORDER BY pup.SuitabilityScore DESC, p.Price ASC;
GO

-- 3. Kategori bazında ürün sayısı, ortalama fiyat ve toplam stok raporu
SELECT
    c.CategoryName,
    COUNT(p.ProductID) AS ProductCount,
    CAST(AVG(p.Price) AS DECIMAL(12,2)) AS AvgPrice,
    MIN(p.Price) AS MinPrice,
    MAX(p.Price) AS MaxPrice,
    SUM(p.StockQuantity) AS TotalStock
FROM dbo.Categories c
LEFT JOIN dbo.Products p ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName
ORDER BY ProductCount DESC;
GO

-- 4. Ürün özelliklerini ürün bazında listeleme
SELECT
    p.ProductName,
    pf.FeatureName,
    pf.FeatureValue
FROM dbo.Products p
INNER JOIN dbo.ProductFeatures pf ON p.ProductID = pf.ProductID
ORDER BY p.ProductID, pf.FeatureID;
GO

-- 5. Sipariş özetleri ve müşteri bilgileri
SELECT
    o.OrderNumber,
    o.OrderDate,
    o.Status,
    c.FullName,
    c.Email,
    o.TotalAmount,
    COUNT(oi.OrderItemID) AS LineCount
FROM dbo.Orders o
INNER JOIN dbo.Customers c ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderItems oi ON o.OrderID = oi.OrderID
GROUP BY o.OrderNumber, o.OrderDate, o.Status, c.FullName, c.Email, o.TotalAmount
ORDER BY o.OrderDate DESC;
GO

-- 6. Sipariş numarası ve e-posta ile sipariş satır detayı (tarihsel UnitPrice kullanarak)
SELECT
    o.OrderNumber,
    o.OrderDate,
    o.Status,
    p.ProductName,
    oi.Quantity,
    oi.UnitPrice,
    (oi.Quantity * oi.UnitPrice) AS LineTotal,
    o.TotalAmount
FROM dbo.Orders o
INNER JOIN dbo.Customers c ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderItems oi ON o.OrderID = oi.OrderID
INNER JOIN dbo.Products p ON oi.ProductID = p.ProductID
WHERE o.OrderNumber = 'SIP-20261220-0001'
  AND c.Email = 'ayse.demir@example.com';
GO

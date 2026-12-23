USE EticaretOneriDB;
GO

-- Sipariş satırı eklendiğinde ürün stoğunu yalnızca bir kez ve toplu (set-based) olarak düşürür.
-- Aynı siparişte aynı ürün birden fazla satırda geçerse miktarlar ürün bazında toplanır.
CREATE OR ALTER TRIGGER dbo.trg_OrderItems_DecreaseStock
ON dbo.OrderItems
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM dbo.Products p
        INNER JOIN (
            SELECT ProductID, SUM(Quantity) AS TotalQty
            FROM inserted
            GROUP BY ProductID
        ) i ON p.ProductID = i.ProductID
        WHERE p.StockQuantity < i.TotalQty
    )
    BEGIN
        THROW 50010, N'Stok yetersiz olduğu için işlem iptal edildi.', 1;
    END

    UPDATE p
    SET p.StockQuantity = p.StockQuantity - i.TotalQty
    FROM dbo.Products p
    INNER JOIN (
        SELECT ProductID, SUM(Quantity) AS TotalQty
        FROM inserted
        GROUP BY ProductID
    ) i ON p.ProductID = i.ProductID;
END;
GO

USE EticaretOneriDB;
GO

-- Senaryo 1: Başarılı Transaction (COMMIT)
-- sp_CreateOrder kendi içinde BEGIN TRANSACTION / COMMIT yönetir.
DECLARE @OrderNo1 VARCHAR(30), @OrderId1 INT, @Total1 DECIMAL(12,2);

EXEC dbo.sp_CreateOrder
    @FullName = N'Caner Özkan',
    @Email = N'caner.ozkan@example.com',
    @Address = N'Beşiktaş, İstanbul',
    @ItemsJson = N'[{"productId": 12, "quantity": 1}, {"productId": 13, "quantity": 1}]',
    @OrderNumber = @OrderNo1 OUTPUT,
    @OrderID = @OrderId1 OUTPUT,
    @TotalAmount = @Total1 OUTPUT;

SELECT @OrderNo1 AS CreatedOrderNumber, @OrderId1 AS CreatedOrderID, @Total1 AS CreatedTotal;
GO

-- Senaryo 2: Hatalı Transaction (ROLLBACK - Yetersiz Stok)
-- Stoktan fazla adet istendiğinde tüm sipariş işlemi geri alınır.
DECLARE @OrderNo2 VARCHAR(30), @OrderId2 INT, @Total2 DECIMAL(12,2);

BEGIN TRY
    EXEC dbo.sp_CreateOrder
        @FullName = N'Hata Testi Kullanıcı',
        @Email = N'rollback.test@example.com',
        @Address = N'Konak, İzmir',
        @ItemsJson = N'[{"productId": 7, "quantity": 999}]',
        @OrderNumber = @OrderNo2 OUTPUT,
        @OrderID = @OrderId2 OUTPUT,
        @TotalAmount = @Total2 OUTPUT;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNo, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

-- Rollback doğrulaması: müşteri ve sipariş kaydedilmemiş olmalıdır.
SELECT COUNT(*) AS RollbackCustomerCount
FROM dbo.Customers
WHERE Email = N'rollback.test@example.com';
GO

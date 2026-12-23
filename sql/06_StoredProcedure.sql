USE EticaretOneriDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_CreateOrder
    @FullName NVARCHAR(120),
    @Email NVARCHAR(150),
    @Address NVARCHAR(350),
    @ItemsJson NVARCHAR(MAX),
    @OrderNumber VARCHAR(30) OUTPUT,
    @OrderID INT OUTPUT,
    @TotalAmount DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Türkçe collation altında büyük 'I' harfinin 'ı' olmaması için e-posta Latin1 ile küçük harfe çevrilir.
    DECLARE @NormalizedEmail NVARCHAR(150) = LOWER(LTRIM(RTRIM(ISNULL(@Email, N''))) COLLATE Latin1_General_CI_AS);
    DECLARE @CleanFullName NVARCHAR(120) = LTRIM(RTRIM(ISNULL(@FullName, N'')));
    DECLARE @CleanAddress NVARCHAR(350) = LTRIM(RTRIM(ISNULL(@Address, N'')));

    IF LEN(@CleanFullName) < 2
        THROW 50001, N'Müşteri ad soyad bilgisi zorunludur.', 1;

    IF LEN(@NormalizedEmail) < 5 OR @NormalizedEmail NOT LIKE '%_@_%._%'
        THROW 50001, N'Geçerli bir e-posta adresi giriniz.', 1;

    IF LEN(@CleanAddress) < 5
        THROW 50001, N'Teslimat adresi zorunludur.', 1;

    IF @ItemsJson IS NULL OR ISJSON(@ItemsJson) <> 1
        THROW 50001, N'Sipariş kalemleri geçerli JSON formatında olmalıdır.', 1;

    DECLARE @OrderLines TABLE (
        LineIndex INT IDENTITY(1,1),
        ProductID INT NOT NULL,
        Quantity INT NOT NULL
    );

    INSERT INTO @OrderLines (ProductID, Quantity)
    SELECT
        TRY_CAST(JSON_VALUE(j.value, '$.productId') AS INT),
        TRY_CAST(JSON_VALUE(j.value, '$.quantity') AS INT)
    FROM OPENJSON(@ItemsJson) j;

    IF NOT EXISTS (SELECT 1 FROM @OrderLines)
        THROW 50001, N'Sipariş en az bir ürün içermelidir.', 1;

    IF EXISTS (SELECT 1 FROM @OrderLines WHERE ProductID IS NULL OR Quantity IS NULL OR Quantity <= 0)
        THROW 50001, N'Sipariş kalemlerindeki ürün ID ve adet bilgileri geçerli olmalıdır.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Eşzamanlı isteklerde aynı e-posta için çift müşteri oluşmasını önlemek amacıyla kilit kullanılır.
        DECLARE @CustomerID INT;
        SELECT @CustomerID = CustomerID
        FROM dbo.Customers WITH (UPDLOCK, HOLDLOCK)
        WHERE Email = @NormalizedEmail;

        IF @CustomerID IS NULL
        BEGIN
            INSERT INTO dbo.Customers (FullName, Email, Address)
            VALUES (@CleanFullName, @NormalizedEmail, @CleanAddress);

            SET @CustomerID = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE dbo.Customers
            SET FullName = @CleanFullName,
                Address = @CleanAddress
            WHERE CustomerID = @CustomerID;
        END

        -- Ürün varlığı ve stok kontrolü (ürün bazında toplam talep üzerinden)
        DECLARE @Requested TABLE (
            ProductID INT PRIMARY KEY,
            TotalQty INT NOT NULL
        );

        INSERT INTO @Requested (ProductID, TotalQty)
        SELECT ProductID, SUM(Quantity)
        FROM @OrderLines
        GROUP BY ProductID;

        IF EXISTS (
            SELECT 1
            FROM @Requested r
            LEFT JOIN dbo.Products p WITH (UPDLOCK) ON p.ProductID = r.ProductID
            WHERE p.ProductID IS NULL
        )
            THROW 50002, N'Siparişte geçersiz ürün ID bulundu.', 1;

        IF EXISTS (
            SELECT 1
            FROM @Requested r
            INNER JOIN dbo.Products p WITH (UPDLOCK) ON p.ProductID = r.ProductID
            WHERE p.StockQuantity < r.TotalQty
        )
            THROW 50003, N'Seçilen ürünlerden biri için yeterli stok bulunmamaktadır.', 1;

        -- Toplam tutar sipariş anındaki ürün fiyatlarından hesaplanır.
        SELECT @TotalAmount = SUM(CAST(ol.Quantity AS DECIMAL(12,2)) * p.Price)
        FROM @OrderLines ol
        INNER JOIN dbo.Products p ON p.ProductID = ol.ProductID;

        DECLARE @SeqNo INT = NEXT VALUE FOR dbo.SeqOrderNumber;
        SET @OrderNumber = 'SIP-' + CONVERT(CHAR(8), GETDATE(), 112) + '-' + RIGHT('0000' + CAST(@SeqNo AS VARCHAR(10)), 4);

        INSERT INTO dbo.Orders (OrderNumber, CustomerID, Status, TotalAmount)
        VALUES (@OrderNumber, @CustomerID, N'Onaylandı', @TotalAmount);

        SET @OrderID = SCOPE_IDENTITY();

        -- Stok düşümü burada yapılmaz; OrderItems AFTER INSERT trigger'ı tek sorumlu olarak stoğu düşürür.
        INSERT INTO dbo.OrderItems (OrderID, ProductID, Quantity, UnitPrice)
        SELECT @OrderID, ol.ProductID, ol.Quantity, p.Price
        FROM @OrderLines ol
        INNER JOIN dbo.Products p ON p.ProductID = ol.ProductID;

        COMMIT TRANSACTION;

        SELECT
            @OrderID AS OrderID,
            @OrderNumber AS OrderNumber,
            @CustomerID AS CustomerID,
            @TotalAmount AS TotalAmount;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

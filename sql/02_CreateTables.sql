USE EticaretOneriDB;
GO

CREATE TABLE dbo.Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(255) NULL,
    CONSTRAINT UQ_Categories_Name UNIQUE (CategoryName)
);
GO

CREATE TABLE dbo.UsagePurposes (
    PurposeID INT IDENTITY(1,1) PRIMARY KEY,
    PurposeName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(255) NULL,
    CONSTRAINT UQ_UsagePurposes_Name UNIQUE (PurposeName)
);
GO

CREATE TABLE dbo.Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    ProductName NVARCHAR(150) NOT NULL,
    Brand NVARCHAR(80) NOT NULL,
    Price DECIMAL(12,2) NOT NULL,
    StockQuantity INT NOT NULL,
    Description NVARCHAR(500) NULL,
    ImageUrl NVARCHAR(300) NULL,
    IsFeatured BIT NOT NULL CONSTRAINT DF_Products_IsFeatured DEFAULT (0),
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Products_CreatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID),
    CONSTRAINT CK_Products_Price CHECK (Price > 0),
    CONSTRAINT CK_Products_Stock CHECK (StockQuantity >= 0)
);
GO

CREATE TABLE dbo.ProductFeatures (
    FeatureID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    FeatureName NVARCHAR(100) NOT NULL,
    FeatureValue NVARCHAR(200) NOT NULL,
    CONSTRAINT FK_ProductFeatures_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID) ON DELETE CASCADE,
    CONSTRAINT UQ_ProductFeatures_Product_Feature UNIQUE (ProductID, FeatureName)
);
GO

CREATE TABLE dbo.ProductUsagePurposes (
    ProductID INT NOT NULL,
    PurposeID INT NOT NULL,
    SuitabilityScore TINYINT NOT NULL,
    RecommendationNote NVARCHAR(250) NOT NULL,
    CONSTRAINT PK_ProductUsagePurposes PRIMARY KEY (ProductID, PurposeID),
    CONSTRAINT FK_PUP_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID) ON DELETE CASCADE,
    CONSTRAINT FK_PUP_Purposes FOREIGN KEY (PurposeID) REFERENCES dbo.UsagePurposes(PurposeID),
    CONSTRAINT CK_PUP_Score CHECK (SuitabilityScore BETWEEN 1 AND 100)
);
GO

-- Müşteriler yalnızca misafir sipariş bilgisi için tutulur; şifre ve rol alanı yoktur.
CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    Email NVARCHAR(150) COLLATE Latin1_General_CI_AS NOT NULL,
    Address NVARCHAR(350) NOT NULL,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Customers_CreatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email),
    CONSTRAINT CK_Customers_Email_Normalized CHECK (
        Email = LOWER(LTRIM(RTRIM(Email)))
        AND LEN(Email) >= 5
        AND Email LIKE '%_@_%._%'
    )
);
GO

CREATE SEQUENCE dbo.SeqOrderNumber
    AS INT
    START WITH 100
    INCREMENT BY 1;
GO

CREATE TABLE dbo.Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    OrderNumber VARCHAR(30) NOT NULL,
    CustomerID INT NOT NULL,
    OrderDate DATETIME2 NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (SYSDATETIME()),
    Status NVARCHAR(30) NOT NULL CONSTRAINT DF_Orders_Status DEFAULT (N'Onaylandı'),
    TotalAmount DECIMAL(12,2) NOT NULL,
    CONSTRAINT UQ_Orders_OrderNumber UNIQUE (OrderNumber),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0),
    CONSTRAINT CK_Orders_Status CHECK (Status IN (N'Onaylandı', N'Hazırlanıyor', N'Kargoda', N'Teslim Edildi', N'İptal Edildi'))
);
GO

-- UnitPrice sipariş anındaki ürün fiyatının kopyasıdır; ürün fiyatı sonradan değişse bile sabit kalır.
CREATE TABLE dbo.OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(12,2) NOT NULL,
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID),
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice > 0)
);
GO

CREATE INDEX IX_Products_Category_Price ON dbo.Products (CategoryID, Price);
CREATE INDEX IX_Orders_CustomerID ON dbo.Orders (CustomerID);
CREATE INDEX IX_OrderItems_OrderID ON dbo.OrderItems (OrderID);
GO

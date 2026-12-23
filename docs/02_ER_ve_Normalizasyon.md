# E-R Diyagramı, İlişkisel Şema ve Normalizasyon Analizi

## 1. Varlıklar, Nitelikler ve İlişkiler

Sistemde gereksiz tablolar (`Users`, `Roles`, `Carts` vb.) eklenmeden yalnızca 8 temel varlık belirlenmiştir:

1. **Categories:** Ürün kategorileri (`CategoryID` PK, `CategoryName` UNIQUE, `Description`)
2. **UsagePurposes:** Kullanım amaçları (`PurposeID` PK, `PurposeName` UNIQUE, `Description`)
3. **Products:** Satışa sunulan ürünler (`ProductID` PK, `CategoryID` FK, `ProductName`, `Brand`, `Price`, `StockQuantity`, `Description`, `ImageUrl`, `IsFeatured`, `CreatedAt`)
4. **ProductFeatures:** Ürünlerin teknik özellikleri (`FeatureID` PK, `ProductID` FK, `FeatureName`, `FeatureValue`)
5. **ProductUsagePurposes:** Ürün–Kullanım Amacı çoktan-çoğa eşleme tablosu (`ProductID` PK/FK, `PurposeID` PK/FK, `SuitabilityScore`, `RecommendationNote`)
6. **Customers:** Sipariş veren misafir müşteriler (`CustomerID` PK, `FullName`, `Email` UNIQUE, `Address`, `CreatedAt`)
7. **Orders:** Sipariş başlık bilgileri (`OrderID` PK, `OrderNumber` UNIQUE, `CustomerID` FK, `OrderDate`, `Status`, `TotalAmount`)
8. **OrderItems:** Sipariş satır detayları (`OrderItemID` PK, `OrderID` FK, `ProductID` FK, `Quantity`, `UnitPrice`)

### Kardinaliteler
- `Categories (1) — (N) Products`: Bir kategoride birden fazla ürün olabilir; her ürün tek bir kategoriye aittir.
- `Products (1) — (N) ProductFeatures`: Bir ürünün birden fazla teknik özelliği olabilir; her özellik tek bir ürüne aittir.
- `Products (M) — (N) UsagePurposes`: Bir ürün birden fazla kullanım amacına uygun olabilir; bir kullanım amacı birden fazla ürünle eşleşebilir. Bu ilişki `ProductUsagePurposes` ara tablosu ile çözülür.
- `Customers (1) — (N) Orders`: Bir müşteri aynı e-posta ile birden fazla sipariş verebilir; her sipariş tek bir müşteriye aittir.
- `Orders (1) — (N) OrderItems`: Bir siparişte birden fazla ürün satırı olabilir; her satır tek bir siparişe aittir.
- `Products (1) — (N) OrderItems`: Bir ürün farklı sipariş satırlarında yer alabilir; her satır tek bir ürünü referans alır.

---

## 2. E-R Diyagramı (Mermaid)

> Not: Aynı şema [02_er_diagram.dbml](02_er_diagram.dbml) dosyasında `dbdiagram.io` formatında da hazırlanmıştır. `dbdiagram.io` sitesine yapıştırıp PNG/PDF/SVG olarak dışa aktarabilir veya `draw.io` (diagrams.net) üzerinde `Arrange -> Insert -> Advanced -> SQL` veya `Mermaid` seçeneğiyle doğrudan görselleştirebilirsiniz.

```mermaid
erDiagram
    Categories ||--o{ Products : "contains"
    Products ||--o{ ProductFeatures : "has"
    Products ||--o{ ProductUsagePurposes : "rated_for"
    UsagePurposes ||--o{ ProductUsagePurposes : "matches"
    Customers ||--o{ Orders : "places"
    Orders ||--|{ OrderItems : "includes"
    Products ||--o{ OrderItems : "ordered_in"

    Categories {
        int CategoryID PK
        nvarchar CategoryName UK
        nvarchar Description
    }

    UsagePurposes {
        int PurposeID PK
        nvarchar PurposeName UK
        nvarchar Description
    }

    Products {
        int ProductID PK
        int CategoryID FK
        nvarchar ProductName
        nvarchar Brand
        decimal Price
        int StockQuantity
        nvarchar Description
        nvarchar ImageUrl
        bit IsFeatured
        datetime2 CreatedAt
    }

    ProductFeatures {
        int FeatureID PK
        int ProductID FK
        nvarchar FeatureName
        nvarchar FeatureValue
    }

    ProductUsagePurposes {
        int ProductID PK, FK
        int PurposeID PK, FK
        tinyint SuitabilityScore
        nvarchar RecommendationNote
    }

    Customers {
        int CustomerID PK
        nvarchar FullName
        nvarchar Email UK
        nvarchar Address
        datetime2 CreatedAt
    }

    Orders {
        int OrderID PK
        varchar OrderNumber UK
        int CustomerID FK
        datetime2 OrderDate
        nvarchar Status
        decimal TotalAmount
    }

    OrderItems {
        int OrderItemID PK
        int OrderID FK
        int ProductID FK
        int Quantity
        decimal UnitPrice
    }
```

---

## 3. İlişkisel Şema

- `Categories` (**CategoryID**, CategoryName, Description)
- `UsagePurposes` (**PurposeID**, PurposeName, Description)
- `Products` (**ProductID**, *CategoryID*, ProductName, Brand, Price, StockQuantity, Description, ImageUrl, IsFeatured, CreatedAt)
- `ProductFeatures` (**FeatureID**, *ProductID*, FeatureName, FeatureValue)
- `ProductUsagePurposes` (**ProductID**, **PurposeID**, SuitabilityScore, RecommendationNote)
- `Customers` (**CustomerID**, FullName, Email, Address, CreatedAt)
- `Orders` (**OrderID**, OrderNumber, *CustomerID*, OrderDate, Status, TotalAmount)
- `OrderItems` (**OrderItemID**, *OrderID*, *ProductID*, Quantity, UnitPrice)

*(Kalın: Primary Key, İtalik: Foreign Key)*

---

## 4. Fonksiyonel Bağımlılıklar ve Normalizasyon (1NF -> 2NF -> 3NF / BCNF)

### 4.1 Temel Fonksiyonel Bağımlılıklar
- **Categories:** `CategoryID -> CategoryName, Description`; `CategoryName -> CategoryID, Description`
- **UsagePurposes:** `PurposeID -> PurposeName, Description`; `PurposeName -> PurposeID, Description`
- **Products:** `ProductID -> CategoryID, ProductName, Brand, Price, StockQuantity, Description, ImageUrl, IsFeatured, CreatedAt`
- **ProductFeatures:** `FeatureID -> ProductID, FeatureName, FeatureValue`; `(ProductID, FeatureName) -> FeatureID, FeatureValue`
- **ProductUsagePurposes:** `(ProductID, PurposeID) -> SuitabilityScore, RecommendationNote`
- **Customers:** `CustomerID -> FullName, Email, Address, CreatedAt`; `Email -> CustomerID, FullName, Address, CreatedAt`
- **Orders:** `OrderID -> OrderNumber, CustomerID, OrderDate, Status, TotalAmount`; `OrderNumber -> OrderID, CustomerID, OrderDate, Status, TotalAmount`
- **OrderItems:** `OrderItemID -> OrderID, ProductID, Quantity, UnitPrice`

### 4.2 Normalizasyon Adımları

- **1NF (Birinci Normal Form):** Tüm tablolarda her hücre atomik tek bir değer tutar. Ürün özellikleri (`RAM: 16GB, Ekran Kartı: RTX 4060` gibi virgülle ayrılmış metinler) `Products` içinde tutulmak yerine `ProductFeatures` tablosuna ayrı satırlar halinde ayrılmıştır. Benzer şekilde bir ürünün birden fazla kullanım amacı `ProductUsagePurposes` tablosuna taşınmıştır.
- **2NF (İkinci Normal Form):** Bileşik anahtar kullanan tek tablo `ProductUsagePurposes (ProductID, PurposeID)` tablosudur. Bu tablodaki `SuitabilityScore` ve `RecommendationNote` alanları ne tek başına `ProductID`'ye ne de tek başına `PurposeID`'ye bağlıdır; her ikisi de birleşik anahtarın tamamına tam fonksiyonel bağımlıdır. Diğer tüm tablolar tek sütunlu surrogate anahtar (`IDENTITY`) kullandığı için kısmi bağımlılık oluşmaz.
- **3NF ve BCNF (Üçüncü Normal Form / Boyce-Codd Normal Formu):**
  - `Categories`, `UsagePurposes`, `Products`, `ProductFeatures`, `ProductUsagePurposes`, `Customers` ve `OrderItems` tablolarında her belirleyici (determinant) bir aday anahtardır (superkey). Geçişli bağımlılık (transitive dependency) yoktur; bu tablolar **BCNF** koşulunu sağlar.
  - **Önemli Tasarım Kararları:**
    1. `OrderItems.UnitPrice` alanı `Products.Price` değerinin sipariş anındaki kopyasıdır. Bu bir veri tekrarı değil, **tarihsel anlık görüntü (historical snapshot)** zorunluluğudur. Ürün fiyatı sonradan değişse bile geçmiş siparişin tutarı bozulmaz; dolayısıyla `UnitPrice`, `ProductID`'ye değil `OrderItemID`'ye bağlıdır ve BCNF'yi bozmaz.
    2. `Orders.TotalAmount` alanı, sipariş oluşturulurken `SUM(OrderItems.UnitPrice * OrderItems.Quantity)` üzerinden hesaplanıp veritabanında saklanır. Teorik olarak `OrderItems` üzerinden türetilebilir bir alan olduğu için kontrollü bir saklama (materialized total) kararıdır; sipariş listeleme sorgularında hızlı okuma ve geçmiş sipariş bütünlüğü için proje gereksinimi doğrultusunda `Orders` tablosunda tutulur ve yalnızca `sp_CreateOrder` tarafından hesaplanır.

### 4.3 Önlenen Anomaliler
- **Ekleme Anomalisi (Insertion Anomaly):** Yeni bir kategori veya kullanım amacı, henüz o kategoriye ait ürün eklenmeden tanımlanabilir.
- **Güncelleme Anomalisi (Update Anomaly):** Bir kategorinin adı veya müşterinin adresi yalnızca tek bir satırda güncellenir; ürün veya sipariş satırlarında tekrar etmez.
- **Silme Anomalisi (Deletion Anomaly):** Bir sipariş veya ürün silindiğinde kategori, kullanım amacı veya müşteri tanımı kaybolmaz.

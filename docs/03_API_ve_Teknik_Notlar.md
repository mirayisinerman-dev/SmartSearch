# REST API Endpoint Listesi ve Teknik Notlar

## 1. Web API Endpointleri

### Katalog ve Öneri
| Metot | Endpoint | Açıklama |
|---|---|---|
| `GET` | `/api/categories` | Tüm kategorileri listeler. |
| `GET` | `/api/purposes` | Tüm kullanım amaçlarını listeler. |
| `GET` | `/api/products` | Ürünleri listeler (`categoryId`, `minPrice`, `maxPrice`, `search`, `sort`, `featured` parametrelerini destekler). |
| `GET` | `/api/products/{id}` | Tek ürünün bilgilerini ve teknik özelliklerini (`ProductFeatures`) döner. |
| `GET` | `/api/recommendations` | Bütçe ve kullanım amacına göre puanlanmış ürün önerilerini döner (`minBudget`, `maxBudget`, `categoryId`, `purposeId`). |

### Misafir Sipariş İşlemleri
| Metot | Endpoint | Açıklama |
|---|---|---|
| `POST` | `/api/orders` | `dbo.sp_CreateOrder` saklı yordamını çağırarak atomik sipariş oluşturur; `OrderNumber`, `TotalAmount` ve sipariş detayını döner. |
| `GET` | `/api/orders` | Son 15 siparişi özet olarak listeler (`Orders.TotalAmount` alanını okur, e-postayı maskeler). |
| `GET` | `/api/orders/{orderNumber}?email=...` | Sipariş numarası ve e-posta eşleşmesini doğrulayarak geçmiş sipariş detayını (`OrderItems.UnitPrice` ve `Orders.TotalAmount`) döner. |

### Yönetim İşlemleri (Yalnızca Yerel Geliştirme / Demo)
| Metot | Endpoint | Açıklama |
|---|---|---|
| `GET` | `/api/admin/status` | Yönetim modunun açık olup olmadığını (`enabled: true/false`) bildirir. |
| `POST` | `/api/admin/products` | Yeni ürün ekler (`AdminGuard` korumalı). |
| `PUT` | `/api/admin/products/{id}` | Ürün fiyat, stok ve bilgilerini günceller (`AdminGuard` korumalı). |
| `DELETE` | `/api/admin/products/{id}` | Ürünü siler (`AdminGuard` korumalı). |
| `GET` | `/api/admin/orders` | Tüm siparişleri tam müşteri bilgileriyle listeler (`AdminGuard` korumalı). |

---

## 2. Kural Tabanlı Öneri Puanlama Mantığı

`RecommendationService` sınıfı tamamen açıklanabilir, deterministik bir ağırlıklı puanlama kullanır:

- **Kullanım Amacı Uygunluğu (%60):** `ProductUsagePurposes.SuitabilityScore` (1–100) değerinden gelir. Kullanım amacı seçilmemişse varsayılan 65 puan kullanılır.
- **Bütçe Uyumu (%30):** Ürün fiyatı seçilen bütçe aralığındaysa `80 + 20 * (Fiyat / MaxBütçe)` formülüyle 80–100 arasında puanlanır (bütçe sınırını aşmadan en yüksek fiyat/performans seçeneklerini öne çıkarır).
- **Stok Durumu (%10):** 10 ve üzeri stokta 100, 3–9 arası stokta 80, 1–2 stokta 60 puan verilir.
- **Sıralama:** `matchScore DESC, price ASC`.
- Her ürün kartında `ProductUsagePurposes.RecommendationNote` + bütçe uyumu + stok bilgisinden oluşan Türkçe bir **"Neden önerildi?"** açıklaması gösterilir.

---

## 3. Stored Procedure, Trigger ve Transaction Görev Ayrımı

- **`dbo.sp_CreateOrder` (`sql/06_StoredProcedure.sql`):**
  - Sipariş sürecinin tek koordinatörü ve transaction sahibidir (`BEGIN TRANSACTION` / `COMMIT` / `CATCH -> ROLLBACK`).
  - Müşteri e-postasını `Latin1_General_CI_AS` ile küçük harfe çevirip boşluklardan arındırır (Türkçe collation altında `I -> ı` dönüşümünü önlemek için).
  - `WITH (UPDLOCK, HOLDLOCK)` ile aynı e-posta varsa mevcut `CustomerID`'yi kullanır, yoksa yeni kayıt ekler.
  - Ürün varlığını ve stok yeterliliğini doğrular; hata durumunda `THROW` ile anlaşılır mesaj verir.
  - `dbo.SeqOrderNumber` üzerinden benzersiz ve okunabilir `SIP-YYYYMMDD-XXXX` sipariş numarası üretir.
  - `OrderItems.UnitPrice` alanına sipariş anındaki `Products.Price` değerini kopyalar; `Orders.TotalAmount` değerini hesaplayıp veritabanına yazar.
  - **Stok düşümü yapmaz** (çift düşümü önlemek için).
- **`dbo.trg_OrderItems_DecreaseStock` (`sql/07_Triggers.sql`):**
  - `OrderItems` tablosuna `AFTER INSERT` olarak çalışır ve stok düşümünün **tek sorumlusudur**.
  - `inserted` tablosunu set-based olarak `GROUP BY ProductID` ile toplar; aynı ürün bir siparişte birden fazla satırda geçse bile stoğu tek seferde doğru miktarda azaltır.
  - Stok yetersizse `THROW 50010` fırlatarak `sp_CreateOrder` içindeki tüm transaction'ın geri alınmasını sağlar.
- **Kapsam Notu:** İlk sürümde sipariş iptalinde otomatik stok iadesi yapan ayrı bir trigger eklenmemiştir.
- **Java Tarafı:** `OrderRepository.createOrderViaProcedure(...)` metodunda `@Transactional` kullanılmaz; transaction yalnızca SQL Server tarafındaki `sp_CreateOrder` tarafından yönetilir.

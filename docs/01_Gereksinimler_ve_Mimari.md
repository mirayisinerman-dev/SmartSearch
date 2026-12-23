# Proje Gereksinimleri, Mimari ve Teknoloji Seçimi

## 1. Proje Özeti ve Amaç
**Proje Adı:** Bütçe ve Kullanım Amacına Göre Ürün Önerisi Sunan E-Ticaret Sistemi

Bu sistem, kullanıcıların üyelik veya giriş yapma zorunluluğu olmadan minimum-maksimum bütçe, kategori ve kullanım amacı (ör. Oyun, Yazılım Geliştirme, Ofis/Günlük, Tasarım, Öğrenci) bilgilerini seçerek kendilerine en uygun ürünleri bulabilmelerini, her ürünün neden önerildiğini açıkça görebilmelerini ve misafir olarak sipariş oluşturabilmelerini sağlar.

Sistemin temel odağı; temiz bir ilişkisel veritabanı tasarımı (E-R, 3NF/BCNF), doğrudan SQL sorguları, Stored Procedure, Trigger ve Transaction yönetimini çalışan sade bir Java Web API ve web arayüzü ile birleştirmektir.

---

## 2. Teknoloji Seçimi ve Karşılaştırma

Proje 3 bilgisayar mühendisliği öğrencisi tarafından geliştirileceği ve ders savunmasında her bileşenin rahatça açıklanması gerektiği için iki farklı mimari yaklaşım karşılaştırılmıştır:

| Kriter | Yaklaşım A (Seçilen): Spring Boot + JdbcTemplate + Vanilla HTML/CSS/JS | Yaklaşım B (Elenen): Spring Data JPA (Hibernate) + React |
|---|---|---|
| Veritabanı Kontrolü | Tablolar tamamen SQL scriptleri ile oluşturulur; SQL sorguları ve Stored Procedure çağrıları doğrudan görülür. | ORM otomatik tablo ve sorgu üretir; dersin ana odağı olan SQL komutları gizlenir. |
| Kod Yalınlığı | Yalnızca Controller, Repository ve öneri puanlaması için tek bir Service sınıfı vardır. | Interface/Impl katmanları, Entity-DTO mapper sınıfları ve Node.js build süreci gerekir. |
| Kurulum ve Çalıştırma | Tek bir Spring Boot uygulaması hem API'yi hem `static/` klasöründeki arayüzü sunar. | Backend ve frontend için iki ayrı sunucu ve ayrı paket yöneticileri gerekir. |
| Savunma Kolaylığı | Üç ekip üyesi de tüm SQL ve Java kodlarını baştan sona okuyup açıklayabilir. | ORM ve frontend framework karmaşıklığı savunmada gereksiz yük oluşturur. |

**Seçim Gerekçesi:** Dersin odak noktası veritabanı tasarımı ve SQL (Stored Procedure, Trigger, Transaction) olduğu için **Microsoft SQL Server + Java (Spring Boot + JdbcTemplate) + Sade HTML/CSS/Vanilla JS** mimarisi seçilmiştir.

---

## 3. Kimlik Doğrulama ve Yönetim Ekranı Sınırı

- **Müşteri Tarafı:** Müşteriler için üyelik, giriş/çıkış, şifre, rol veya JWT bulunmaz. Sipariş sırasında Ad Soyad, E-posta ve Adres alınır; aynı e-posta ile tekrar sipariş verildiğinde mevcut müşteri kaydı kullanılır.
- **Yönetim Ekranı (Demo Sınırı):** İlk sürümde kapsamı büyütmemek için ayrı bir yönetici giriş/hesap sistemi eklenmemiştir. Bunun yerine ürün CRUD ve sipariş listeleme endpoint'leri (`/api/admin/**`) **çift katmanlı ortam kontrolü** ile sınırlandırılmıştır:
  1. Uygulama yalnızca `dev` profili (`app.admin.enabled=true`) aktifken izin verir; varsayılan (`application.properties`) yapılandırmada kapalıdır.
  2. Backend (`AdminGuard`), gelen isteğin yalnızca `localhost` (`127.0.0.1` veya `::1`) üzerinden geldiğini doğrular.
- Bu yaklaşım yerel geliştirme ve ders demosu için güvenli ve sade bir sınır sağlar; yalnızca arayüzü gizlemek yerine backend düzeyinde erişimi engeller.

---

## 4. Temel Varsayımlar ve Kapsam Sınırları

1. Ödeme adımı gerçek bir sanal POS entegrasyonu yerine simüle edilir.
2. Ürün öneri mekanizması tamamen kural tabanlı ve açıklanabilirdir (makine öğrenmesi kullanılmaz).
3. İlk sürümde sipariş iptal edildiğinde otomatik stok iadesi yapan ayrı bir trigger eklenmemiştir; stok düşümü yalnızca `OrderItems` tablosundaki `AFTER INSERT` trigger'ı tarafından tek seferde yapılır.
4. Sepet verisi misafir kullanıcı deneyimine uygun olarak tarayıcıda `localStorage` üzerinde tutulur; sipariş onaylandığında veritabanına kaydedilir.

---

## 5. Grup Görev Dağılımı (3 Öğrenci)

- **Öğrenci 1 (Veritabanı ve SQL):** E-R diyagramı, normalizasyon analizi, tablo ve kısıtlama scriptleri (`01`–`05`), Stored Procedure (`06`), Trigger (`07`), Transaction (`08`) ve SSMS test senaryoları (`09`).
- **Öğrenci 2 (Java Backend ve Web API):** Spring Boot projesi, `JdbcTemplate` repository sınıfları, kural tabanlı öneri puanlama servisi, REST controller'lar ve `AdminGuard` ortam koruması.
- **Öğrenci 3 (Frontend ve Arayüz):** HTML sayfaları (ana sayfa/öneri, katalog, sepet/sipariş, sipariş sorgulama, demo yönetim), responsive CSS tasarımı ve `fetch` API ile backend bağlantıları.
- **Ortak Aşama:** Uçtan uca entegrasyon, test senaryolarının birlikte çalıştırılması ve savunma provası.

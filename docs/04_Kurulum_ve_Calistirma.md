# Kurulum ve Çalıştırma Talimatları

## 1. Gereksinimler
- **Microsoft SQL Server** (Yerel kurulum; proje SQL Server 2025 Developer Edition üzerinde test edilmiştir)
- **Java JDK 21 veya üzeri** (JDK 23 ile test edilmiştir)
- **Maven 3.9+** (veya IntelliJ IDEA içindeki gömülü Maven)
- **SSMS** (SQL Server Management Studio) veya `sqlcmd`

---

## 2. Veritabanını Kurma

Scriptleri `sql/` klasöründen sırasıyla SSMS üzerinde veya PowerShell'den çalıştırın:

1. `sql/01_CreateDatabase.sql` — `EticaretOneriDB` veritabanını oluşturur.
2. `sql/02_CreateTables.sql` — 8 tabloyu, kısıtlamaları, indeksleri ve `SeqOrderNumber` sequence nesnesini oluşturur.
3. `sql/03_InsertSampleData.sql` — 9 kategori, 5 kullanım amacı, 30 ürün, 97 teknik özellik, 75 öneri eşlemesi ve 2 örnek siparişi ekler.
4. `sql/06_StoredProcedure.sql` — `dbo.sp_CreateOrder` saklı yordamını oluşturur.
5. `sql/07_Triggers.sql` — `dbo.trg_OrderItems_DecreaseStock` trigger'ını oluşturur.

Opsiyonel inceleme ve rapor ekran görüntüsü scriptleri:
- `sql/04_SelectQueries.sql` — Raporlama, JOIN ve örnek öneri sorguları
- `sql/05_InsertUpdateDelete.sql` — Temel CRUD örnekleri
- `sql/08_Transactions.sql` — COMMIT ve ROLLBACK örnekleri
- `sql/09_TestScenarios.sql` — SSMS üzerinde tek tek çalıştırılıp ekran görüntüsü alınabilecek 6 kapsamlı test senaryosu (işlem öncesi ve sonrası SELECT sorgularıyla)

PowerShell üzerinden hızlı kurulum örneği (Windows Authentication):
```powershell
foreach ($f in @("01_CreateDatabase.sql","02_CreateTables.sql","03_InsertSampleData.sql","06_StoredProcedure.sql","07_Triggers.sql")) {
    sqlcmd -S localhost -E -C -b -f 65001 -i "sql\$f"
}
```

---

## 3. SQL Server TCP/IP ve Bağlantı Ayarları (JDBC İçin)

Java JDBC sürücüsü (`mssql-jdbc`) SQL Server'a TCP/IP (varsayılan port `1433`) üzerinden bağlanır.

1. **SQL Server Configuration Manager** uygulamasını açın.
2. `SQL Server Network Configuration -> Protocols for MSSQLSERVER` altında **TCP/IP** protokolünü **Enabled** yapın.
3. TCP/IP özelliklerinde **IP Addresses -> IPAll -> TCP Port** değerinin `1433` olduğundan emin olun.
4. `SQL Server (MSSQLSERVER)` servisini yeniden başlatın.
5. `backend/src/main/resources/application.properties.example` dosyasını `application.properties` olarak kopyalayıp kendi SQL Server bilgilerinizi girin:

```properties
spring.datasource.url=jdbc:sqlserver://localhost:1433;databaseName=EticaretOneriDB;encrypt=true;trustServerCertificate=true;
spring.datasource.username=eticaret_user
spring.datasource.password=SIFRENIZ
```

*(Eğer SQL Server yalnızca Windows Authentication kullanıyorsa, SSMS'te sunucu özelliklerinden "SQL Server and Windows Authentication mode" seçilip bir SQL kullanıcı hesabı oluşturulabilir veya JDBC URL'sine `;integratedSecurity=true` eklenerek Microsoft JDBC Auth DLL'i tanımlanabilir.)*

---

## 4. Uygulamayı Çalıştırma

### Normal Mod (Yönetim CRUD Kapalı — Varsayılan)
```powershell
cd backend
mvn spring-boot:run
```

### Yerel Demo / Geliştirme Modu (Yönetim CRUD Yalnızca Localhost'ta Açık)
```powershell
cd backend
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

*(Sistem PATH'inde `mvn` yoksa IntelliJ IDEA üzerinden `backend/pom.xml` dosyasını açıp `EticaretApplication` sınıfını `-Dspring.profiles.active=dev` VM/Run parametresiyle çalıştırabilirsiniz.)*

Uygulama açıldıktan sonra tarayıcıda:
- Ana Sayfa ve Ürün Önerisi: `http://localhost:8080/index.html`
- Tüm Ürünler ve Detay: `http://localhost:8080/products.html`
- Sepet ve Misafir Sipariş: `http://localhost:8080/cart.html`
- Sipariş Sorgulama: `http://localhost:8080/orders.html`
- Yönetim Ekranı (yalnızca `dev` + `localhost`): `http://localhost:8080/admin.html`

# Bütçe ve Kullanım Amacına Göre Ürün Önerisi Sunan E-Ticaret Sistemi

Üniversite **Veri Tabanı Sistemleri** dersi dönem projesi kapsamında geliştirilmiş, sade ve açıklanabilir ürün öneri + misafir sipariş e-ticaret uygulaması.

## Teknoloji Yığını
- **Veritabanı:** Microsoft SQL Server (tamamen SQL scriptleri ile, ORM/Hibernate olmadan)
- **Backend:** Java 21 + Spring Boot 3.4 + `JdbcTemplate` (katmansız/minimal mimari)
- **Frontend:** Sade HTML5, CSS3 ve Vanilla JavaScript (`backend/src/main/resources/static/`)

## Klasör Yapısı
- `docs/` — Gereksinimler, mimari karşılaştırma, E-R diyagramı (`Mermaid` + `dbdiagram.io`), normalizasyon analizi, API dokümantasyonu ve kurulum kılavuzu
- `sql/` — `01_CreateDatabase.sql` dosyasından `09_TestScenarios.sql` dosyasına kadar tüm SQL Server scriptleri
- `backend/` — Spring Boot Web API ve gömülü statik web arayüzü

## Hızlı Başlangıç
Detaylı adımlar için [Kurulum ve Çalıştırma Talimatları](docs/04_Kurulum_ve_Calistirma.md) dosyasına bakın.

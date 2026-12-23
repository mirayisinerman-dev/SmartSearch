USE EticaretOneriDB;
GO

INSERT INTO dbo.Categories (CategoryName, Description) VALUES
(N'Dizüstü Bilgisayar', N'Taşınabilir oyun, yazılım, ofis ve öğrenci bilgisayarları'),
(N'Masaüstü Bilgisayar', N'Yüksek performanslı hazır sistemler ve iş istasyonları'),
(N'Monitör', N'Yüksek yenileme hızlı oyuncu ve renk doğruluğu yüksek tasarım monitörleri'),
(N'Klavye & Mouse', N'Mekanik oyuncu klavyeleri, ergonomik ofis setleri ve hassas fareler'),
(N'Kulaklık & Ses', N'Oyuncu kulaklıkları, mikrofonlu ofis kulaklıkları ve stüdyo ses ürünleri'),
(N'Depolama (SSD & HDD)', N'Yüksek hızlı NVMe M.2 SSD ve taşınabilir harici disk çözümleri'),
(N'Web Kamerası & Mikrofon', N'Yayın, ders ve toplantılar için HD web kameraları ve USB mikrofonlar'),
(N'Ağ & Bağlantı', N'Wi-Fi 6 router, ağ adaptörleri ve USB-C çoklayıcı ekipmanlar'),
(N'Oyuncu & Ofis Koltuğu', N'Uzun çalışma ve oyun seansları için ergonomik koltuklar');
GO

INSERT INTO dbo.UsagePurposes (PurposeName, Description) VALUES
(N'Oyun', N'Yüksek FPS, hızlı tepki süresi ve güçlü grafik performansı'),
(N'Yazılım Geliştirme', N'Çoklu çekirdek, yüksek RAM kapasitesi ve hızlı SSD performansı'),
(N'Ofis ve Günlük', N'Sessiz çalışma, uzun pil ömrü ve bütçe dostu günlük kullanım'),
(N'Tasarım ve Video', N'Yüksek renk doğruluğu, güçlü GPU ve render performansı'),
(N'Öğrenci', N'Taşınabilirlik, fiyat/performans dengesi ve ders/proje uyumluluğu');
GO

INSERT INTO dbo.Products (CategoryID, ProductName, Brand, Price, StockQuantity, Description, ImageUrl, IsFeatured) VALUES
(1, N'Lenovo IdeaPad 3 15', N'Lenovo', 14500.00, 18, N'Günlük ofis işleri ve üniversite dersleri için hafif ve sessiz dizüstü bilgisayar.', NULL, 1),
(1, N'HP Victus 15 RTX 3050', N'HP', 24900.00, 12, N'1080p oyun ve orta düzey yazılım projeleri için dengeli oyuncu dizüstü bilgisayarı.', NULL, 1),
(1, N'ASUS TUF Gaming A15 RTX 4060', N'ASUS', 38500.00, 8, N'Modern AAA oyunlar ve 3D/video render işlemleri için yüksek performanslı laptop.', NULL, 1),
(1, N'Apple MacBook Air M2 16GB', N'Apple', 44900.00, 7, N'Uzun pil ömrü ve sessiz mimarisiyle yazılım geliştirme ve tasarım için ideal.', NULL, 1),
(1, N'Acer Aspire 5 i5 16GB', N'Acer', 19200.00, 15, N'16GB RAM ve hızlı SSD ile öğrenci ve yazılım başlangıç seviyesi için güçlü seçenek.', NULL, 0),

(2, N'GameGaraj Nova RTX 3060 Hazır Sistem', N'GameGaraj', 19800.00, 10, N'20.000 TL bütçe bandında 1080p akıcı oyun performansı sunan masaüstü sistem.', NULL, 1),
(2, N'MSI MAG Codex RTX 4070 Masaüstü', N'MSI', 54000.00, 5, N'2K/4K oyun ve ağır video kurgu süreçleri için üst seviye masaüstü bilgisayar.', NULL, 0),
(2, N'Dell OptiPlex 7010 Ofis Sistemi', N'Dell', 16500.00, 14, N'Kurumsal ofis yazılımları ve çoklu sekme kullanımı için kararlı masaüstü.', NULL, 0),

(3, N'AOC 24G2SP 24" 165Hz IPS Monitör', N'AOC', 5800.00, 22, N'1ms tepki süresi ve 165Hz yenileme hızıyla rekabetçi oyuncular için IPS monitör.', NULL, 1),
(3, N'LG UltraFine 27" 4K IPS Monitör', N'LG', 13900.00, 9, N'%99 sRGB renk kapsamıyla grafik tasarım, fotoğraf ve yazılım geliştirme için net ekran.', NULL, 0),
(3, N'Samsung Essential S3 24" 75Hz Monitör', N'Samsung', 3450.00, 30, N'Göz koruma modlu, bütçe dostu ofis ve öğrenci monitörü.', NULL, 0),

(4, N'Logitech G305 Kablosuz Oyuncu Mouse', N'Logitech', 1650.00, 35, N'HERO sensör ve 1ms kablosuz gecikme ile rekabetçi oyunlar için hafif fare.', NULL, 0),
(4, N'Redragon K552 Mekanik Oyuncu Klavyesi', N'Redragon', 1450.00, 25, N'Kırmızı switch ve kompakt TKL tasarımıyla fiyat/performans mekanik klavye.', NULL, 0),
(4, N'Logitech MX Keys S Kablosuz Klavye', N'Logitech', 4200.00, 16, N'Uzun süreli kodlama ve yazı yazma konforu sunan sessiz akıllı klavye.', NULL, 0),

(5, N'HyperX Cloud III Oyuncu Kulaklığı', N'HyperX', 3250.00, 20, N'Uzun oyun seansları için konforlu yastıklar ve net mikrofon kalitesi.', NULL, 1),
(5, N'Sony WH-CH720N Kablosuz Kulaklık', N'Sony', 4100.00, 14, N'Aktif gürültü engelleme özelliğiyle ders çalışma ve ofis toplantıları için ideal.', NULL, 0),

(6, N'Samsung 990 PRO 1TB NVMe M.2 SSD', N'Samsung', 4250.00, 24, N'7450 MB/s okuma hızıyla oyun yükleme ve büyük proje derleme sürelerini kısaltır.', NULL, 1),
(6, N'SanDisk Extreme 1TB Taşınabilir SSD', N'SanDisk', 3890.00, 18, N'Darbeye ve suya dayanıklı gövdesiyle video ve proje yedekleme için taşınabilir SSD.', NULL, 0),
(6, N'Kingston NV2 500GB NVMe SSD', N'Kingston', 1650.00, 40, N'Ekonomik fiyatıyla mevcut bilgisayarını hızlandırmak isteyenler için NVMe SSD.', NULL, 0),

(7, N'Logitech C920 HD Pro Webcam', N'Logitech', 2950.00, 19, N'1080p net görüntü ve çift mikrofonla çevrimiçi ders ve toplantılar için klasik seçim.', NULL, 0),
(7, N'HyperX SoloCast USB Mikrofon', N'HyperX', 2450.00, 16, N'Dokunmatik susturma sensörlü, tak-çalıştır kardioid USB yayın ve toplantı mikrofonu.', NULL, 1),
(7, N'Elgato Facecam 1080p60 Webcam', N'Elgato', 5400.00, 9, N'Sony sensörlü, 60 FPS akıcı görüntü sunan yayıncı ve içerik üretici kamerası.', NULL, 0),

(8, N'TP-Link Archer AX55 Wi-Fi 6 Router', N'TP-Link', 2790.00, 21, N'Düşük gecikmeli Wi-Fi 6 bağlantısı ile ev ofis ve çevrimiçi oyunlarda kararlı internet.', NULL, 0),
(8, N'Anker PowerExpand 8-in-1 USB-C Hub', N'Anker', 1950.00, 28, N'4K HDMI, Gigabit Ethernet, SD kart ve 100W PD şarj destekli çoklayıcı.', NULL, 0),

(9, N'Hawk Fab V4 Kumaş Oyuncu Koltuğu', N'Hawk', 8900.00, 11, N'Nefes alan kumaş döşeme ve bel-boyun destek yastıklarıyla uzun saatler konfor sunar.', NULL, 1),
(9, N'xDrive 15''li Plus Ergonomik Çalışma Koltuğu', N'xDrive', 9600.00, 8, N'Ayarlanabilir kolçak ve sırt mekanizmasıyla yazılım ve ofis çalışanları için ergonomik koltuk.', NULL, 0),

(4, N'Logitech MX Master 3S Kablosuz Mouse', N'Logitech', 3950.00, 17, N'Sessiz tıklama, MagSpeed kaydırma tekerleği ve çoklu cihaz geçişiyle üretkenlik faresi.', NULL, 0),
(4, N'SteelSeries QcK Large Gaming Mousepad', N'SteelSeries', 690.00, 45, N'Kaymaz kauçuk tabanlı, mikro dokuma yüzeyli geniş oyuncu mousepad.', NULL, 0),
(3, N'ASUS ROG Strix 27" 240Hz QHD Monitör', N'ASUS', 16900.00, 7, N'2K çözünürlük ve 240Hz Fast IPS panelle rekabetçi oyun ve net çalışma alanı.', NULL, 0),
(5, N'Razer BlackShark V2 X Oyuncu Kulaklığı', N'Razer', 2150.00, 26, N'Hafif tasarımı ve pasif gürültü izolasyonuyla fiyat/performans oyuncu kulaklığı.', NULL, 0),
(1, N'MSI Cyborg 15 A13VF i7 RTX 4060', N'MSI', 41900.00, 9, N'13. Nesil Intel Core i7-13620H işlemci ve RTX 4060 ekran kartlı ince tasarım oyuncu ve mühendislik dizüstü bilgisayarı.', NULL, 1);
GO

INSERT INTO dbo.ProductFeatures (ProductID, FeatureName, FeatureValue) VALUES
(1, N'İşlemci', N'Intel Core i5-1235U'),
(1, N'RAM', N'8 GB DDR4'),
(1, N'Depolama', N'512 GB NVMe SSD'),
(1, N'Ekran', N'15.6 inç FHD 60Hz'),

(2, N'İşlemci', N'Intel Core i5-12450H'),
(2, N'Ekran Kartı', N'NVIDIA RTX 3050 4GB'),
(2, N'RAM', N'16 GB DDR4'),
(2, N'Ekran', N'15.6 inç FHD 144Hz'),

(3, N'İşlemci', N'AMD Ryzen 7 7735HS'),
(3, N'Ekran Kartı', N'NVIDIA RTX 4060 8GB'),
(3, N'RAM', N'16 GB DDR5'),
(3, N'Ekran', N'15.6 inç FHD 144Hz IPS'),

(4, N'İşlemci', N'Apple M2 (8 Çekirdek)'),
(4, N'RAM', N'16 GB Birleşik Bellek'),
(4, N'Depolama', N'512 GB SSD'),
(4, N'Pil Ömrü', N'18 Saate Kadar'),

(5, N'İşlemci', N'Intel Core i5-1335U'),
(5, N'RAM', N'16 GB DDR4'),
(5, N'Depolama', N'512 GB NVMe SSD'),
(5, N'Ağırlık', N'1.76 kg'),

(6, N'İşlemci', N'AMD Ryzen 5 5600'),
(6, N'Ekran Kartı', N'NVIDIA RTX 3060 12GB'),
(6, N'RAM', N'16 GB DDR4 3200MHz'),
(6, N'Depolama', N'500 GB NVMe SSD'),

(7, N'İşlemci', N'Intel Core i7-14700F'),
(7, N'Ekran Kartı', N'NVIDIA RTX 4070 12GB'),
(7, N'RAM', N'32 GB DDR5'),
(7, N'Depolama', N'1 TB NVMe SSD'),

(8, N'İşlemci', N'Intel Core i5-13500'),
(8, N'RAM', N'16 GB DDR4'),
(8, N'Depolama', N'512 GB SSD'),

(9, N'Yenileme Hızı', N'165 Hz'),
(9, N'Tepki Süresi', N'1 ms MPRT'),
(9, N'Panel Tipi', N'Fast IPS'),

(10, N'Çözünürlük', N'3840x2160 (4K UHD)'),
(10, N'Renk Kapsamı', N'%99 sRGB'),
(10, N'Panel Tipi', N'IPS'),

(11, N'Çözünürlük', N'1920x1080 FHD'),
(11, N'Yenileme Hızı', N'75 Hz'),
(11, N'Göz Koruma', N'Flicker-Free & Eye Saver'),

(12, N'Sensör', N'HERO 12.000 DPI'),
(12, N'Bağlantı', N'LIGHTSPEED 1ms Kablosuz'),
(12, N'Ağırlık', N'99 g'),

(13, N'Anahtar Tipi', N'Outemu Kırmızı Mekanik'),
(13, N'Düzen', N'TKL (Kompakt)'),
(13, N'Aydınlatma', N'RGB'),

(14, N'Bağlantı', N'Bluetooth & Logi Bolt'),
(14, N'Çoklu Cihaz', N'3 Cihaza Kadar Geçiş'),
(14, N'Tuş Yapısı', N'Sessiz Düşük Profil'),

(15, N'Sürücü', N'53 mm Açılı Sürücü'),
(15, N'Mikrofon', N'Çıkarılabilir Gürültü Önleyici'),
(15, N'Bağlantı', N'USB-C / USB-A / 3.5 mm'),

(16, N'Gürültü Engelleme', N'Aktif Gürültü Engelleme (ANC)'),
(16, N'Pil Ömrü', N'35 Saat (ANC Açık)'),
(16, N'Bağlantı', N'Bluetooth 5.2'),

(17, N'Kapasite', N'1 TB'),
(17, N'Okuma / Yazma Hızı', N'7450 / 6900 MB/s'),
(17, N'Arayüz', N'PCIe Gen4 x4 NVMe M.2'),

(18, N'Kapasite', N'1 TB'),
(18, N'Aktarım Hızı', N'1050 MB/s USB 3.2 Gen2'),
(18, N'Dayanıklılık', N'IP65 Suya ve Toza Dayanıklı'),

(19, N'Kapasite', N'500 GB'),
(19, N'Okuma / Yazma Hızı', N'3500 / 2100 MB/s'),
(19, N'Arayüz', N'PCIe Gen4 NVMe M.2'),

(20, N'Çözünürlük', N'1080p 30 FPS Full HD'),
(20, N'Mikrofon', N'Çift Stereo Mikrofon'),
(20, N'Bağlantı', N'USB-A Tak-Çalıştır'),

(21, N'Kutup Deseni', N'Kardioid (Yönlü)'),
(21, N'Özel Özellik', N'Dokunmatik Susturma + LED'),
(21, N'Bağlantı', N'USB-C'),

(22, N'Çözünürlük', N'1080p 60 FPS Sıkıştırmasız'),
(22, N'Sensör', N'Sony STARVIS CMOS'),
(22, N'Bağlantı', N'USB 3.0 Type-C'),

(23, N'Standart', N'Wi-Fi 6 (AX3000)'),
(23, N'Portlar', N'1x Gigabit WAN + 4x Gigabit LAN'),
(23, N'Özellik', N'OFDMA & MU-MIMO Düşük Gecikme'),

(24, N'Portlar', N'4K HDMI, 2x USB-A, Ethernet, SD/TF'),
(24, N'Güç Aktarımı', N'100W USB-C Power Delivery'),
(24, N'Gövde', N'Alüminyum Kompakt Tasarım'),

(25, N'Döşeme', N'Nefes Alan Dokuma Kumaş'),
(25, N'Kolçak', N'3D Ayarlanabilir Kolçak'),
(25, N'Yatış Açısı', N'180 Derece Mekanizma'),

(26, N'Ergonomi', N'Ayarlanabilir Bel ve Boyun Desteği'),
(26, N'Taşıma Kapasitesi', N'120 kg Class-4 Amortisör'),
(26, N'Kolçak', N'3D Yumuşak Yüzeyli'),

(27, N'Sensör', N'8000 DPI Darkfield (Cam Yüzey Destekli)'),
(27, N'Bağlantı', N'Bluetooth & Logi Bolt (3 Cihaz)'),
(27, N'Tekerlek', N'MagSpeed Elektromanyetik Kaydırma'),

(28, N'Boyut', N'450 x 400 x 2 mm (Large)'),
(28, N'Yüzey', N'Mikro Dokuma Kumaş'),
(28, N'Taban', N'Kaymaz Kauçuk'),

(29, N'Çözünürlük', N'2560x1440 (QHD)'),
(29, N'Yenileme Hızı', N'240 Hz / 1 ms GTG'),
(29, N'Panel Tipi', N'Fast IPS (G-Sync Uyumlu)'),

(30, N'Sürücü', N'50 mm TriForce Sürücü'),
(30, N'Ağırlık', N'240 g Ultra Hafif'),
(30, N'Bağlantı', N'3.5 mm Jak'),

(31, N'İşlemci', N'Intel Core i7-13620H (13. Nesil)'),
(31, N'Ekran Kartı', N'NVIDIA GeForce RTX 4060 Laptop GPU'),
(31, N'RAM', N'16 GB'),
(31, N'Depolama', N'512 GB NVMe SSD');
GO

INSERT INTO dbo.ProductUsagePurposes (ProductID, PurposeID, SuitabilityScore, RecommendationNote) VALUES
(1, 3, 92, N'Sessiz çalışması ve 512GB SSD ile ofis ve günlük işler için ekonomik seçim.'),
(1, 5, 90, N'Hafif gövdesi ve uygun fiyatıyla üniversite dersleri için dengeli performans sunar.'),

(2, 1, 86, N'RTX 3050 ve 144Hz ekran ile popüler e-spor ve 1080p oyunları akıcı çalıştırır.'),
(2, 2, 82, N'16GB RAM ve H serisi işlemcisiyle IDE ve derleme süreçlerinde rahatlık sağlar.'),
(2, 5, 84, N'Hem ders projeleri hem oyun için tek cihaz arayan öğrenciler için uygundur.'),

(3, 1, 96, N'RTX 4060 8GB ve 144Hz IPS ekran ile güncel oyunlarda yüksek FPS performansı sunar.'),
(3, 4, 91, N'Güçlü GPU ve DDR5 bellek yapısı video kurgu ve 3D sahnelerde hızlı render verir.'),
(3, 2, 88, N'Çok çekirdekli Ryzen 7 işlemci sanal makine ve Docker ortamları için güçlüdür.'),

(4, 2, 95, N'16GB bellek, sessiz tasarım ve uzun pil ömrüyle mobil yazılım geliştirme için idealdir.'),
(4, 4, 90, N'Yüksek renk doğruluğuna sahip ekranı ve M2 medya motoruyla tasarımda verimlidir.'),
(4, 3, 88, N'Gün boyu şarj gerektirmeyen taşınabilir ofis deneyimi sunar.'),

(5, 5, 94, N'16GB RAM ve güncel i5 işlemcisiyle mühendislik öğrencileri için fiyat/performans lideri.'),
(5, 2, 85, N'16GB RAM sayesinde IDE, veritabanı ve tarayıcı sekmelerini aynı anda rahat taşır.'),
(5, 3, 89, N'Hızlı açılış ve akıcı çoklu görev performansı ile ofis kullanımına uygundur.'),

(6, 1, 93, N'20.000 TL bandında RTX 3060 12GB ekran kartıyla yüksek fiyat/performanslı oyun sistemi.'),
(6, 4, 83, N'12GB VRAM kapasitesi video düzenleme ve grafik yazılımlarında avantaj sağlar.'),
(6, 2, 80, N'Ryzen 5 5600 ve 16GB RAM ile yerel veritabanı ve backend projelerinde akıcıdır.'),

(7, 1, 98, N'RTX 4070 ve 32GB DDR5 bellek ile 2K/4K yüksek ayarlarda kesintisiz oyun deneyimi.'),
(7, 4, 96, N'i7-14700F ve 32GB RAM ile ağır video kurgu ve 3D render işlerinde yüksek hız.'),

(8, 3, 94, N'Kurumsal ofis uygulamaları ve yoğun tablo işlemleri için kararlı masaüstü performansı.'),
(8, 2, 79, N'16GB RAM ve çok çekirdekli i5 işlemci ile ofis içi yazılım geliştirme ortamına uygundur.'),

(9, 1, 95, N'165Hz yenileme hızı ve 1ms tepki süresiyle FPS oyunlarında akıcı görüntü sağlar.'),
(9, 5, 82, N'Uygun fiyatlı IPS paneliyle hem ders hem oyun için dengeli monitördür.'),

(10, 4, 96, N'4K çözünürlük ve %99 sRGB renk doğruluğuyla tasarım ve fotoğraf işleri için uygundur.'),
(10, 2, 93, N'4K keskin metin gösterimi uzun kodlama seanslarında göz yorgunluğunu azaltır.'),

(11, 3, 91, N'Göz koruma modu ve ekonomik fiyatıyla ofis masaları için sade monitör.'),
(11, 5, 90, N'Bütçe dostu fiyatı ve FHD çözünürlüğüyle öğrenci çalışma masaları için idealdir.'),

(12, 1, 92, N'1ms kablosuz tepki süresi ve hafif yapısıyla oyunlarda yüksek hassasiyet sunar.'),
(12, 5, 84, N'Kablosuz taşınabilirliği ve uzun pil ömrüyle çantada taşımaya uygundur.'),

(13, 1, 89, N'Kırmızı mekanik anahtarlarıyla bütçe dostu, hızlı tepkili oyuncu klavyesi.'),
(13, 2, 78, N'Kompakt TKL yerleşimiyle masada alan kazandırır.'),

(14, 2, 95, N'Sessiz ve ergonomik tuş yapısıyla uzun kodlama oturumları için yüksek konfor sunar.'),
(14, 3, 94, N'Üç cihaza kadar tek tuşla geçiş özelliğiyle ofis verimliliğini artırır.'),

(15, 1, 94, N'Net mikrofonu ve konforlu kulak yastıklarıyla uzun oyun oturumları için güçlü seçim.'),
(15, 5, 80, N'Çevrimiçi dersler ve oyun için tek kulaklık arayanlara uygundur.'),

(16, 3, 92, N'Aktif gürültü engelleme özelliği ofis toplantılarında odaklanmayı kolaylaştırır.'),
(16, 5, 93, N'Kütüphane ve yurt ortamında gürültüyü azaltarak ders çalışmayı kolaylaştırır.'),

(17, 1, 95, N'7450 MB/s okuma hızı ile modern oyunlarda yükleme ekranlarını minimuma indirir.'),
(17, 2, 94, N'Büyük projelerde derleme, Docker imajı ve veritabanı disk işlemlerini hızlandırır.'),
(17, 4, 96, N'4K/8K ham video dosyalarını takılmadan işlemek için yüksek yazma hızı sunar.'),

(18, 4, 92, N'1050 MB/s hızı ve dayanıklı yapısıyla video projelerini sahada taşımak için idealdir.'),
(18, 5, 88, N'Ders notları ve proje yedeklerini güvenle taşımak için hafif harici depolama.'),
(18, 3, 86, N'Ofis dosyalarının hızlı yedeklenmesi ve taşınması için pratik çözüm.'),

(19, 5, 93, N'Bütçe dostu fiyatıyla öğrenci bilgisayarlarına hızlı depolama yükseltmesi sağlar.'),
(19, 3, 90, N'Günlük sistem açılışını ve ofis uygulamalarının hızını belirgin şekilde artırır.'),
(19, 1, 84, N'Ekonomik NVMe depolama arayan oyuncular için yeterli okuma hızı sunar.'),

(20, 3, 94, N'Çevrimiçi toplantılarda net 1080p görüntü ve yerleşik stereo ses kalitesi verir.'),
(20, 5, 91, N'Uzaktan ders ve sunumlar için tak-çalıştır güvenilir kamera.'),
(20, 2, 87, N'Uzaktan çalışan yazılım ekipleri için günlük toplantılarda net görüntü sağlar.'),

(21, 1, 91, N'Oyun içi iletişim ve yayınlarda arka plan gürültüsünü azaltan yönlü mikrofon.'),
(21, 4, 93, N'Video seslendirme ve podcast kayıtları için temiz ses kalitesi sunar.'),
(21, 5, 86, N'Çevrimiçi sunum ve proje savunmalarında sesin net iletilmesini sağlar.'),

(22, 4, 95, N'60 FPS sıkıştırmasız görüntü ve Sony sensörle içerik üreticileri için üst seviye kamera.'),
(22, 1, 92, N'Oyun yayınlarında düşük ışıkta bile akıcı ve net görüntü verir.'),

(23, 1, 93, N'Wi-Fi 6 ve düşük gecikme desteğiyle çevrimiçi oyunlarda ping dalgalanmasını azaltır.'),
(23, 3, 91, N'Aynı anda çok sayıda cihazın bağlı olduğu ev-ofis ortamında kararlı bağlantı sunar.'),
(23, 2, 88, N'Büyük paket indirme ve uzaktan erişim süreçlerinde yüksek bant genişliği sağlar.'),

(24, 2, 92, N'Tek USB-C portundan harici monitör, kablolu ağ ve şarjı aynı anda yönetir.'),
(24, 4, 90, N'SD/TF kart okuyucu ve 4K HDMI çıkışı ile tasarım iş akışını kolaylaştırır.'),
(24, 5, 89, N'İnce dizüstü kullanan öğrenciler için sunum ve laboratuvar bağlantılarında pratiktir.'),
(24, 3, 91, N'Ofis masasında tüm çevre birimlerini tek kabloda toplar.'),

(25, 1, 94, N'Nefes alan kumaş yüzeyi ve bel desteğiyle uzun oyun oturumlarında terletmez.'),
(25, 2, 90, N'Uzun kodlama seanslarında duruş desteği ve 3D kolçak rahatlığı sunar.'),

(26, 2, 93, N'Ayarlanabilir bel-boyun desteğiyle gün boyu masa başında kod yazanlar için idealdir.'),
(26, 3, 92, N'Ergonomik sırt mekanizmasıyla ev-ofis çalışma konforunu yükseltir.'),
(26, 4, 89, N'Uzun kurgu ve tasarım süreçlerinde ergonomik oturma pozisyonu sağlar.'),

(27, 2, 96, N'Hızlı kaydırma tekerleği ve sessiz tıklamasıyla uzun kod dosyalarında verimliliği artırır.'),
(27, 4, 95, N'8000 DPI hassasiyet ve yatay kaydırma tekerleğiyle zaman çizelgesi ve tasarım için idealdir.'),
(27, 3, 94, N'Üç cihaz arasında anında geçiş özelliğiyle ofis işlerinde büyük kolaylık sağlar.'),

(28, 1, 90, N'Geniş yüzeyi ve kaymaz tabanıyla düşük DPI oyunlarda kesintisiz fare kontrolü sunar.'),
(28, 5, 85, N'Uygun fiyatlı ve dayanıklı masa aksesuarı arayan öğrenciler için idealdir.'),

(29, 1, 97, N'240Hz yenileme hızı ve QHD çözünürlüğüyle rekabetçi oyunlarda üst düzey netlik verir.'),
(29, 4, 90, N'27 inç QHD Fast IPS ekran geniş çalışma alanı ve canlı renkler sunar.'),

(30, 1, 91, N'240g hafifliği ve net ses ayrımıyla uygun bütçeli güçlü oyuncu kulaklığı.'),
(30, 5, 88, N'Hem ders hem oyun için hafif ve ekonomik kulaklık arayan öğrenciler için uygundur.'),

(31, 1, 96, N'i7-13620H işlemci ve RTX 4060 ekran kartıyla güncel oyunlarda yüksek FPS performansı sunar.'),
(31, 2, 92, N'13. Nesil i7 işlemci ve 16GB RAM ile IDE, SQL Server ve derleme süreçlerinde çok hızlıdır.'),
(31, 4, 91, N'RTX 4060 GPU hızlandırması sayesinde video kurgu ve 3D projelerde güçlü render performansı verir.'),
(31, 5, 87, N'İnce ve taşınabilir kasasıyla hem mühendislik projeleri hem oyun için güçlü bir seçimdir.');
GO

INSERT INTO dbo.Customers (FullName, Email, Address) VALUES
(N'Ayşe Demir', N'ayse.demir@example.com', N'Kadıköy, İstanbul'),
(N'Mehmet Kaya', N'mehmet.kaya@example.com', N'Çankaya, Ankara'),
(N'Zeynep Yılmaz', N'zeynep.yilmaz@example.com', N'Bornova, İzmir');
GO

-- İlk açılışta sipariş listeleme ve sorgulama ekranlarını test edebilmek için 2 örnek sipariş
INSERT INTO dbo.Orders (OrderNumber, CustomerID, OrderDate, Status, TotalAmount) VALUES
('SIP-20261220-0001', 1, '2026-12-20T14:30:00', N'Teslim Edildi', 25600.00),
('SIP-20261221-0002', 2, '2026-12-21T11:15:00', N'Hazırlanıyor', 21450.00);
GO

INSERT INTO dbo.OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 6, 1, 19800.00),
(1, 9, 1, 5800.00),
(2, 5, 1, 19200.00),
(2, 12, 1, 1650.00),
(2, 13, 1, 600.00);
GO

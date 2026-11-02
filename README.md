# 🚀 Akıllı Stok ve Depo Yönetim Sistemi (TechCompanyStore)

> **İnceleme Uyarısı:** Bu repo, projenin mimarisini, kullanılan teknolojileri ve ekran görüntülerini sergilemek amacıyla **Public (Açık)** olarak sunulmaktadır. Kaynak kodlar ticari/gizlilik nedenleriyle özel (Private) depoda tutulmaktadır.

---

## 📌 Proje Hakkında
Bu proje, işletmelerin stok takibini, cari hesaplarını ve ürün giriş-çıkışlarını anlık olarak yönetebilmesi için geliştirilmiş çapraz platform bir masaüstü uygulamasıdır.

- **Canlı Demo / Yayın:** [Varsa Web Linki veya Demo Videosu Linki]
- **Geliştirici:** Abdülbaki Kağıt

---

## 🖼️ Uygulama Ekran Görüntüleri

### 1. Ana Kontrol Paneli (Dashboard)
![Dashboard Ekran Görüntüsü](https://raw.githubusercontent.com/kullanici-adi/repo-adi/main/images/dashboard.png)
*Özet satış grafikleri, kritik stok uyarıları ve günlük ciro analizi.*

### 2. Stok ve Envanter Yönetimi
![Stok Sayfası](https://raw.githubusercontent.com/kullanici-adi/repo-adi/main/images/inventory.png)
*Barkod tarama destekli hızlı ürün ekleme ve SQLite tabanlı arama ekranı.*

---

## 🛠️ Kullanılan Teknolojiler

- **Frontend / UI:** React, Tailwind CSS
- **Masaüstü Mimari:** Electron, Node.js
- **Veritabanı:** SQLite (Yerel, yüksek performanslı veritabanı)
- **Araçlar & Kütüphaneler:** Chart.js, IPC Main/Renderer Pattern

---

## ⚙️ Öne Çıkan Mimari ve Özellikler

1. **Çevrimdışı Çalışma Mimarisi:** İnternet bağlantısı olmadan SQLite veritabanı üzerinden milisaniyeler içinde veri okuma/yazma.
2. **Güvenli IPC İletişimi:** Electron ana süreci ile arayüz arasında tam izole edilmiş güvenli veri iletim kanalları.
3. **Gelişmiş Raporlama:** Excel ve PDF formatında otomatik fatura/stok çıktısı oluşturma.

---

## 📬 İletişim & Detaylı Bilgi
Projeyi inceleyen şirket yetkilileri veya akademisyenler, kaynak kodların belirli bölümlerini veya canlı demoyu incelemek isterlerse benimle iletişime geçebilirler:

- **E-posta:** ornek@email.com
- **LinkedIn:** linkedin.com/in/kullanici-adi

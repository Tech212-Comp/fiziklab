# 🚀 Akıllı Stok ve Depo Yönetim Sistemi (TechCompanyStore)

> **İnceleme Uyarısı:** Bu repo, projenin mimarisini, kullanılan teknolojileri ve ekran görüntülerini sergilemek amacıyla **Public (Açık)** olarak sunulmaktadır. Kaynak kodlar ticari/gizlilik nedenleriyle özel (Private) depoda tutulmaktadır.

---

## 📌 Proje Hakkında
Bu proje, işletmelerin stok takibini, cari hesaplarını ve ürün giriş-çıkışlarını anlık olarak yönetebilmesi için geliştirilmiş çapraz platform bir masaüstü uygulamasıdır.


- **Geliştirici:** Abdülbaki Kağıt 

👨‍💻 Neler Yaptık?

Flutter ve Firebase kullanarak uçtan uca bir mobil uygulama geliştirdik.

Öğrenciler için enerji sistemi, haftalık XP tabanlı liderlik tablosu ve reklam/VIP gelir modeli kurguladık.

Öğretmenlerin ve adminlerin içerik ekleyebildiği, öğrencilerin ise sadece kendi verilerini görebildiği güvenli bir rol yönetimi (RBAC) mimarisi kurduk.

Projemizin kaynak kodlarını GitHub'da açık hale getirdik. Geliştirici arkadaşlar inceleyebilir:
🔗 https://github.com/Tech212-Comp/fiziklab

Bu zorlu süreçte emeği geçen ekip arkadaşlarım Ahmet Büyükgüçlü ve Muhammet Eren Blut'a teşekkürler!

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

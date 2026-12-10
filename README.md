# 🚀 Akıllı Stok ve Depo Yönetim Sistemi (TechCompanyStore)

> **İnceleme Uyarısı:** Bu repo, projenin mimarisini, kullanılan teknolojileri ve ekran görüntülerini sergilemek amacıyla **Public (Açık)** olarak sunulmaktadır. Kaynak kodlar ticari/gizlilik nedenleriyle özel (Private) depoda tutulmaktadır.

---

## 📌 Proje Hakkında
Fiziklab kısa öz şekilde ve hızlıca öğrenip hızlı quizler ile çabuk öğrenip leaderboarda ilk sıralara yerleşme.

- **Geliştirici:** Abdülbaki Kağıt 
 
- Neler Yaptık?

Flutter ve Firebase kullanarak uçtan uca bir mobil uygulama geliştirdik.

Öğrenciler için enerji sistemi, haftalık XP tabanlı liderlik tablosu ve reklam/VIP gelir modeli kurguladık.

Öğretmenlerin ve adminlerin içerik ekleyebildiği, öğrencilerin ise sadece kendi verilerini görebildiği güvenli bir rol yönetimi (RBAC) mimarisi kurduk.

Projemizin kaynak kodlarını GitHub'da açık hale getirdik. Geliştirici arkadaşlar inceleyebilir:
🔗 https://github.com/Tech212-Comp/fiziklab

Bu zorlu süreçte emeği geçen ekip arkadaşlarım Ahmet Büyükgüçlü ve Muhammet Eren Blut'a teşekkürler!

---

## 🛠️ Kullanılan Teknolojiler

- Mobil Uygulama: Flutter, Dart

- Arka Plan ve Veritabanı: Firebase (Cloud Firestore - NoSQL)

- Kimlik Doğrulama: Firebase Authentication (E-posta/Şifre ve Google Sign-In)

- Güvenlik: Firestore Güvenlik Kuralları (Role-Based Access Control)

- Yerelleştirme: Flutter Localizations (Türkçe dil desteği)

- Sürüm Kontrolü: Git, GitHub

- Geliştirme Ortamı: Android Studio / VS Code

---

## ⚙️ Öne Çıkan Mimari ve Özellikler

- Oyunlaştırılmış Öğrenme: Duolingo tarzı alışkanlık döngüsü (seri, enerji, puan) fiziğe uyarlandı.

- Dinamik Enerji Sistemi: Normal üyeler için 10, VIP üyeler için 20 enerji kapasitesi. Farklı bekleme süreleri ve reklam izleyerek enerji yenileme.

- Haftalık Liderlik Tablosu: Haftalık kazanılan XP'ye göre sıralama. Her Pazartesi otomatik sıfırlanan rekabetçi yapı.

- Quiz Motoru: Çoktan seçmeli, doğru/yanlış ve boşluk doldurma soru tipleri. İlk deneme başarısı takibi ve hatalı cevap puanlandırması.

- Rol Bazlı Yetkilendirme: Admin, öğretmen ve öğrenci rolleri. Firestore güvenlik kuralları ile veri erişim kontrolü.

- İçerik Yönetim Paneli: Adminler ve öğretmenler için ders ve soru ekleme, düzenleme ve silme özellikleri.

- Uygulama İçi Satın Alma (Simülasyon): VIP üyelik için Google Play arayüzü simülasyonu ile ödeme akışı deneyimi.

- Kullanıcı Arayüzü: Yuvarlak hatlı bileşenler, dolgulu form alanları ve sade bir renk paleti ile mobil uyumlu tasarım.

- Güvenlik: API anahtarları ve hassas veriler .gitignore ile korunmaktadır. KVKK standartlarına uygun veri gizliliği.

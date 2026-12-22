<p align="center">
  <img src="assets/images/OnkoTakipLogo.png" alt="OnkoTakip+ Logo" width="130" />
</p>

<h1 align="center">OnkoTakip+</h1>

<p align="center">
  <strong>Onkoloji Hastaları İçin Yapay Zeka Destekli Tedavi, Duygu ve Sağlık Takip Mobil Uygulaması</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.8+-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?style=flat-square&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/Gemini%20AI-2.5%20Flash-8E75B2?style=flat-square&logo=google&logoColor=white" alt="Gemini AI" />
  <img src="https://img.shields.io/badge/Google%20Maps-Places%20API-4285F4?style=flat-square&logo=googlemaps&logoColor=white" alt="Google Maps" />
  <img src="https://img.shields.io/badge/T%C3%9CB%C4%B0TAK-Destekli%20Proje-059669?style=flat-square" alt="TÜBİTAK Destekli Proje" />
</p>

<p align="center">
  <a href="https://hndnacar.github.io/onkotakip.html">Proje Vitrini</a> •
  <a href="#temel-özellikler-ve-modüller">10 Modül</a> •
  <a href="#ekran-görüntüleri">13 Ekran Görüntüsü</a> •
  <a href="#kullanılan-teknolojiler">Teknolojiler</a> •
  <a href="#kurulum-ve-çalıştırma">Kurulum</a>
</p>

---

## Genel Bakış

**OnkoTakip+**, onkoloji tedavi sürecindeki hastaların tıbbi süreçlerini düzenli biçimde takip etmelerine, duygusal destek almalarına ve günlük yaşamlarını kolaylaştırmalarına yardımcı olmak amacıyla **Flutter** ve **Firebase** ile geliştirilmiş kapsamlı bir mobil sağlık uygulamasıdır.

Uygulama; **Gemini AI** tabanlı empatik Duygu Asistanı, PDF tıbbi raporları çözümleyen **NLP analiz motoru**, kemoterapi/radyoterapi kür-seans takibi, tedavi ve semptom günlüğü, doktor randevu takvimi, 81 ili kapsayan sağlık haritası, anonim hasta topluluğu ve bilişsel mini oyunlar gibi pek çok modülü tek çatı altında sunar.

---

## Temel Özellikler ve Modüller

### 1. Kimlik Doğrulama & Hesap Yönetimi
- **Karşılama, Giriş Yap, Kayıt Ol ve Şifre Sıfırlama** ekranları (`Firebase Authentication`).
- Kullanıcı kayıt sırasında ad, soyad, cinsiyet, yaşanan şehir (81 il) ve yaş bilgilerinin `Cloud Firestore` üzerinde saklanması.

### 2. Ana Sayfa & Yapay Zeka Destekli Duygu Asistanı
- **Gemini 2.5 Flash** entegrasyonu ile onkoloji hastalarına özel, empatik Türkçe sohbet desteği (`lib/services/gemini_service.dart`).
- Hızlı duygu seçimi (Mutlu, Üzgün, Stresli, Yorgun) ve son 7 günlük **Duygu Geçmişi** arşivi.
- **Günlük Notlarım**: İyilikler, farkındalıklar ve zorlayıcı anların tarih bazlı kaydedilmesi.
- **Günün Enerjisi**: Animasyonlu nefes egzersizi, pozitif olumlama kartları ve farkındalık görevleri.

### 3. Tedavi Takip Modülü
- **Klinik Bilgiler**: Kanser türü, hastalık evresi ve tedavi protokolünün geçmiş kaydıyla birlikte güncellenmesi.
- **Fiziksel Parametreler**: Vücut ağırlığı (kg), günlük su tüketimi (litre) ve iştah durumu takibi.
- **İlaç Rehberim & Yan Etki/Semptom Günlüğü**: Zaman damgalı geçmiş listeleri ve kayıt silme/ekleme desteği.

### 4. Kemo & Radyo Takvimi
- Kemoterapi kür ve radyoterapi seans hedeflerinin belirlenmesi ve yüzdelik ilerleme çubukları.
- Sıradaki tedavi randevusu için kalan gün sayacı ve geçmiş tedavi seanslarına hasta/doktor notu ekleme.

### 5. Rapor & Belgeler (PDF + NLP Analiz Motoru)
- Cihazdan PDF formatında tıbbi rapor yükleme (`file_picker` + `syncfusion_flutter_pdf`).
- Çıkarılan metin üzerinden kritik, metabolik ve iyileşme belirteçlerini tespit eden **NLP analiz motoru** ve doktora sorulabilecek otomatik soru önerileri.

### 6. Aynı Yolculuktayız (Anonim Topluluk)
- Profil ekranından paylaşılan yolculuk hikayelerinin anonim rumuzlarla ("Anonim Savaşçı") diğer hastalarla güvenli biçimde paylaşılması ve okunması.

### 7. Doktor Takvimi
- Takvim üzerinden gün seçerek doktor adı, hastane ve saat bilgileriyle randevu planlama ve günlük randevu listeleme.

### 8. Mini & Bilişsel Oyunlar ("Eğlence Vakti")
- Tedavi sürecinde zihni dinç tutmak ve odaklanmayı desteklemek için 5 farklı egzersiz:
  - **Hafıza Oyunu**
  - **Dikkat Testi**
  - **Kelime Egzersizi**
  - **Mit mi Gerçek mi?** (Onkoloji hakkında doğru bilinen yanlışlar)
  - **Hız Testi**

### 9. Sağlık Haritası (Google Maps & Places API)
- Türkiye'nin 81 ilini destekleyen harita görünümü (`google_maps_flutter`).
- Kullanıcının kayıtlı şehrine otomatik odaklanma ve yakındaki **Hastaneler**, **Doktorlar** ve **Eczaneler** için tek dokunuşla filtreleme ve detay paneli.

### 10. Profilim
- Kişisel bilgilerin (ad, soyad, şehir, yaş, cinsiyet) anlık güncellenmesi ve anonim yolculuk hikayesinin düzenlenmesi.

---

## Ekran Görüntüleri

### Giriş & Kayıt Akışı

<table>
  <tr>
    <td align="center">
      <img src="docs/screenshots/01_karsilama.png" width="220" alt="Karşılama Ekranı" /><br />
      <sub><b>01. Karşılama Ekranı</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/02_giris_yap.png" width="220" alt="Giriş Yap" /><br />
      <sub><b>02. Giriş Yap</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/03_kayit_ol.png" width="220" alt="Kayıt Ol" /><br />
      <sub><b>03. Kayıt Ol</b></sub>
    </td>
  </tr>
</table>

### Ana Sayfa, Navigasyon & Tedavi Takibi

<table>
  <tr>
    <td align="center">
      <img src="docs/screenshots/04_ana_sayfa.png" width="220" alt="Ana Sayfa ve Duygu Asistanı" /><br />
      <sub><b>04. Ana Sayfa & Duygu Asistanı</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/05_yan_menu.png" width="220" alt="Yan Menü" /><br />
      <sub><b>05. Yan Menü (Drawer)</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/06_tedavi_takip.png" width="220" alt="Tedavi Takip Modülü" /><br />
      <sub><b>06. Tedavi Takip Modülü</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/screenshots/12_kemo_radyo.png" width="220" alt="Kemo ve Radyo Takvimi" /><br />
      <sub><b>07. Kemo & Radyo Takvimi</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/07_rapor_belgeler.png" width="220" alt="Rapor ve Belgeler" /><br />
      <sub><b>08. Rapor & Belgeler (NLP)</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/09_doktor_takvimi.png" width="220" alt="Doktor Takvimi" /><br />
      <sub><b>09. Doktor Takvimi</b></sub>
    </td>
  </tr>
</table>

### Topluluk, Bilişsel Oyunlar, Harita & Profil

<table>
  <tr>
    <td align="center">
      <img src="docs/screenshots/08_ayni_yolculuktayiz.png" width="220" alt="Aynı Yolculuktayız" /><br />
      <sub><b>10. Aynı Yolculuktayız</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/10_mini_oyunlar.png" width="220" alt="Mini ve Bilişsel Oyunlar" /><br />
      <sub><b>11. Mini & Bilişsel Oyunlar</b></sub>
    </td>
    <td align="center">
      <img src="docs/screenshots/11_google_maps.png" width="220" alt="Sağlık Haritası" /><br />
      <sub><b>12. Sağlık Haritası</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="3">
      <img src="docs/screenshots/13_profil.png" width="220" alt="Profilim" /><br />
      <sub><b>13. Profilim</b></sub>
    </td>
  </tr>
</table>

---

## Kullanılan Teknolojiler

| Kategori | Teknoloji / Paket |
| :--- | :--- |
| **Framework & Dil** | Flutter, Dart (`sdk: ^3.8.1`), Material 3 |
| **Kimlik & Veritabanı** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` |
| **Yapay Zeka** | `google_generative_ai` (Gemini 2.5 Flash) |
| **Harita & Konum** | `google_maps_flutter`, Google Places Nearby Search API, `http` |
| **PDF & Belge İşleme** | `file_picker`, `syncfusion_flutter_pdf` |
| **Durum Yönetimi & UI** | `provider`, `fl_chart`, `lottie`, `audioplayers`, `intl` |
| **Güvenlik & Yapılandırma** | `flutter_dotenv` (`.env` ile API anahtarı yönetimi) |

---

## Proje Yapısı

```text
onko_takip_app/
├── assets/
│   └── images/
│       └── OnkoTakipLogo.png
├── docs/
│   └── screenshots/              # Uygulama içi ekran görüntüleri
├── lib/
│   ├── main.dart                 # Uygulama girişi, tema, rotalar ve karşılama ekranı
│   ├── giris_yap.dart            # Firebase e-posta/şifre ile giriş ekranı
│   ├── kayit_ol.dart             # Yeni kullanıcı kaydı ve Firestore profil oluşturma
│   ├── sifre_sifirlama.dart      # Firebase şifre sıfırlama bağlantısı gönderme
│   ├── ana_sayfa.dart            # Duygu Asistanı, günlük notlar ve nefes/olumlama araçları
│   ├── tedaviTakipModül.dart     # Klinik bilgiler, fiziksel parametreler, ilaç ve semptom takibi
│   ├── kemoradyo.dart            # Kemoterapi ve radyoterapi seans/kür ilerleme takibi
│   ├── raporBelgeler.dart        # PDF rapor yükleme ve NLP tabanlı metin çözümleme
│   ├── ayniYolculuktayiz.dart    # Anonim hasta hikayeleri ve topluluk akışı
│   ├── doktorTakvimi.dart        # Randevu planlama ve takvim görünümü
│   ├── miniBilişselOyunlar.dart  # 5 adet bilişsel mini oyun
│   ├── googleMaps.dart           # 81 il destekli hastane, doktor ve eczane haritası
│   ├── profilSayfasi.dart        # Kişisel bilgiler ve yolculuk hikayesi düzenleme
│   └── services/
│       └── gemini_service.dart   # Gemini AI duygu analizi ve destek servisi
├── .env.example                  # Örnek ortam değişkenleri şablonu
├── .gitignore                    # Hassas dosyaların git dışında tutulması
└── pubspec.yaml
```

---

## Kurulum ve Çalıştırma

### 1. Gereksinimler
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.8.1`)
- Android Studio / Xcode ve bir emülatör veya fiziksel cihaz
- Bir Firebase projesi (Authentication + Cloud Firestore etkin)
- Google Gemini API anahtarı ve Google Maps / Places API anahtarı

### 2. Repoyu Klonlayın ve Paketleri Yükleyin

```bash
git clone https://github.com/hndnacar/onto_takip_app.git
cd onto_takip_app
flutter pub get
```

### 3. Ortam Değişkenlerini (`.env`) Yapılandırın

Güvenlik amacıyla tüm API anahtarları repo dışında tutulmaktadır. Proje kök dizinindeki `.env.example` dosyasını `.env` olarak kopyalayıp kendi anahtarlarınızı girin:

```bash
cp .env.example .env
```

`.env` içeriği:

```env
GEMINI_API_KEY=your_gemini_api_key_here
GOOGLE_MAPS_API_KEY=your_google_maps_api_key_here
```

> **Not:** `android/app/build.gradle.kts`, Android `AndroidManifest.xml` içindeki `GOOGLE_MAPS_API_KEY` değerini otomatik olarak kök `.env` (veya `android/local.properties`) dosyasından okur.

### 4. Firebase Yapılandırma Dosyalarını Ekleyin

Firebase Console üzerinden uygulamanızı kaydedin ve yapılandırma dosyalarını ilgili dizinlere yerleştirin (bu dosyalar `.gitignore` içindedir):
- **Android:** `android/app/google-services.json`
- **iOS:** `ios/Runner/GoogleService-Info.plist`

### 5. Uygulamayı Çalıştırın

```bash
flutter run
```

---

## Güvenlik ve Gizlilik

- `.env`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` ve `lib/firebase_options.dart` dosyaları `.gitignore` ile sürüm kontrolünden hariç tutulmuştur.
- Uygulama kodunda sabit (hardcoded) API anahtarı bulunmamaktadır; tüm anahtarlar çalışma/derleme zamanında ortam dosyalarından okunur.

---

## Tıbbi Sorumluluk Reddi

> **Uyarı:** OnkoTakip+ yalnızca bilgilendirme, kişisel takip ve duygusal destek amaçlıdır. Uygulama içerisindeki yapay zeka yanıtları ve NLP rapor özetleri **tıbbi tanı veya tedavi tavsiyesi niteliği taşımaz** ve uzman hekim görüşünün yerine geçmez. Tüm tıbbi kararlarınız için mutlaka onkoloji uzmanınıza danışınız.

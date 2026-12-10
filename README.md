# Cuaca — Flutter Weather App

Aplikasi pemantau cuaca lintas platform berbasis **Flutter** dengan **Clean Architecture (feature-first)**, state management **Riverpod**, sumber data **OpenWeatherMap API**, serta integrasi **Firebase** (Auth, Firestore, Cloud Messaging, Analytics, dan Crashlytics). Antarmukanya memadukan *living sky header* yang adaptif dan kartu bergaya *frosted glass*, dilengkapi prakiraan per jam dan mingguan, peta radar cuaca 4 layer, *cache* offline berbasis Hive, *home screen widget*, serta **Firebase Cloud Functions** terjadwal untuk mengirim notifikasi peringatan cuaca ekstrem.

### Fitur Utama
- **Cuaca saat ini & tampilan *Living Sky*:** menampilkan kondisi cuaca langsung dari lokasi perangkat (GPS via `geolocator` & `geocoding`) di dalam `LivingSkyHeader` dengan kartu `FrostedGlassCard` dan grid metrik cuaca lengkap.
- **Prakiraan per jam & mingguan:** menyajikan daftar prakiraan bertahap per jam (`HourlyForecastList`) serta prakiraan beberapa hari ke depan (`WeeklyForecastList`) melalui OpenWeatherMap API.
- **Peta radar cuaca interaktif (`flutter_map`):** menampilkan overlay tile cuaca dengan **4 pilihan layer** — **Curah Hujan** (`precipitation_new`), **Awan** (`clouds_new`), **Suhu** (`temp_new`), dan **Angin** (`wind_new`).
- **Mode offline & cache lokal (Hive):** menyimpan hasil respons cuaca di `weather_cache_box` dengan masa berlaku **20 menit** serta daftar lokasi di `saved_locations_box` agar data terakhir tetap terbaca saat koneksi terputus.
- **Autentikasi & sinkronisasi akun Firebase:** mendukung login anonim (`sign_in_anonymously`), penautan akun Google (`link_with_google`), dan sinkronisasi data pengguna ke Cloud Firestore.
- **Notifikasi peringatan & *Home Screen Widget*:** dilengkapi `flutter_local_notifications`, `workmanager`, `home_widget`, serta fungsi server **`checkWeatherAlerts`** (TypeScript) yang berjalan setiap **2 jam** untuk memantau peringatan cuaca resmi, hujan/badai petir, maupun suhu di atas `38°C` lalu mengirim *push notification* lewat FCM.
- **Pengaturan preferensi fleksibel:** mendukung ganti satuan pengukuran (`metric` / `imperial`), tema tampilan (`light`, `dark`, `system`), dan pengelolaan notifikasi menggunakan `shared_preferences`.

---

## Navigasi & Layar Aplikasi

Navigasi diatur dengan **GoRouter** (`lib/routing/app_router.dart`) dengan 4 tab utama pada `NavigationBar` dan 3 layar sekunder:

| Rute | Layar | Keterangan |
| :--- | :--- | :--- |
| `/home` | `HomeScreen` | Tab **Cuaca** — *living sky header*, kartu cuaca terkini, metrik, & prakiraan per jam |
| `/forecast` | `ForecastScreen` | Tab **Prakiraan** — ringkasan prakiraan cuaca mingguan / multi-hari |
| `/radar` | `RadarMapScreen` | Tab **Radar** — peta cuaca interaktif dengan 4 layer (*Curah Hujan, Awan, Suhu, Angin*) |
| `/settings` | `SettingsScreen` | Tab **Pengaturan** — satuan (`metric`/`imperial`), tema, & preferensi notifikasi |
| `/manage-locations` | `ManageLocationsScreen` | Pengelolaan lokasi tersimpan (diakses melalui Pengaturan) |
| `/account` | `AccountScreen` | Manajemen akun Firebase (login anonim, tautkan Google, & keluar) |
| `/about` | `AboutScreen` | Informasi singkat mengenai aplikasi |

---

## Teknologi & Paket Utama

| Layer | Teknologi / Paket |
| :--- | :--- |
| **Framework & SDK** | Flutter · Dart SDK `^3.12.2` |
| **Arsitektur & Routing** | Clean Architecture (*data / domain / presentation*) · `go_router` |
| **State Management** | `flutter_riverpod` · `riverpod_annotation` · `riverpod_generator` |
| **Jaringan & Error Handling** | `dio` · `fpdart` · `connectivity_plus` |
| **Penyimpanan Lokal** | `hive` · `hive_flutter` · `shared_preferences` · `flutter_dotenv` |
| **Lokasi & Peta** | `geolocator` · `geocoding` · `flutter_map` · `latlong2` |
| **Notifikasi & Widget** | `flutter_local_notifications` · `workmanager` · `home_widget` |
| **Firebase & Backend** | `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore`, `firebase_messaging`, `firebase_analytics`, `firebase_crashlytics`, & Cloud Functions (`functions/`) |
| **Pengujian** | `flutter_test`, `mocktail`, `fake_cloud_firestore`, `firebase_auth_mocks` |

---

## Struktur Folder

```text
.
├── lib/
│   ├── core/
│   │   ├── constants/              # Konstanta API OpenWeatherMap & pengaturan cache/prefs
│   │   ├── error/                  # Definisi Exception & Failure
│   │   ├── firebase/               # Bootstrap & konfigurasi firebase_options
│   │   ├── network/                # Dio client & pengecekan konektivitas
│   │   ├── theme/                  # Konfigurasi tema aplikasi
│   │   ├── utils/                  # Formatter tanggal & konverter satuan
│   │   └── widgets/                # Komponen ulang pakai (FrostedGlassCard, loading, error)
│   ├── features/
│   │   ├── auth/                   # Autentikasi anonim & penautan Google Sign-In
│   │   ├── location/               # Deteksi GPS & penyimpanan lokasi
│   │   ├── notification_widget/    # Registrasi token FCM & pembaruan home widget
│   │   ├── radar_map/              # Peta radar cuaca & 4 layer OpenWeatherMap
│   │   ├── settings/               # Layar pengaturan & tentang aplikasi
│   │   └── weather/                # Data cuaca terkini, prakiraan per jam, & mingguan
│   ├── routing/
│   │   └── app_router.dart         # Definisi rute GoRouter & bottom NavigationBar
│   ├── app.dart                    # Root widget aplikasi
│   └── main.dart                   # Entry point aplikasi
├── functions/
│   └── src/
│       ├── checkWeatherAlerts.ts   # Cloud Function terjadwal tiap 2 jam untuk alert FCM
│       └── index.ts                # Export Firebase Cloud Functions
├── test/
│   ├── weather_repository_test.dart
│   └── widget_test.dart
├── .env.example                    # Template OWM_API_KEY & OWM_BASE_URL
├── firebase.json                   # Konfigurasi proyek Firebase
├── firestore.rules                 # Aturan keamanan Firestore
├── pubspec.yaml                    # Daftar dependensi Flutter & aset .env
└── README.md
```

---

## Cara Menjalankan di Lokal

Pastikan **Flutter SDK** (kompatibel dengan Dart `^3.12.2`) sudah terpasang serta Anda memiliki API key dari **OpenWeatherMap**.

1. **Clone repositori & masuk ke direktori proyek:**
   ```bash
   git clone https://github.com/alvinhibatullah/cuaca.git
   cd cuaca
   ```
2. **Buat file `.env` di folder utama dari `.env.example`:**
   ```bash
   cp .env.example .env
   ```
   Isi API key Anda di dalamnya (file `.env` wajib ada karena terdaftar sebagai aset di `pubspec.yaml` untuk `flutter_dotenv`):
   ```env
   OWM_API_KEY=api_key_openweathermap_anda
   OWM_BASE_URL=https://api.openweathermap.org
   ```
3. **Unduh dependensi Flutter:**
   ```bash
   flutter pub get
   ```
4. **Jalankan generator kode (jika mengubah provider Riverpod):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
5. **Jalankan aplikasi:**
   ```bash
   flutter run
   ```
6. **Menjalankan pengujian unit & widget:**
   ```bash
   flutter test
   ```

### Catatan Firebase & Cloud Functions
- Fitur sinkronisasi akun, Firestore, dan push notification membutuhkan konfigurasi proyek Firebase aktif (`android/app/google-services.json` & `lib/core/firebase/firebase_options.dart`).
- Untuk men-deploy fungsi peringatan cuaca terjadwal di `functions/`, siapkan secret `OWM_API_KEY` di environment Firebase Functions, masuk ke folder `functions/`, jalankan `npm install`, lalu deploy menggunakan Firebase CLI (`firebase deploy --only functions`).
- *(Dokumen spesifikasi arsitektur lengkap versi sebelumnya tetap tersimpan di riwayat commit Git.)*

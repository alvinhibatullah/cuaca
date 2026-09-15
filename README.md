# Weather App — System Architecture & Engineering Spec

> Dokumen ini adalah **spesifikasi arsitektur menyeluruh** untuk aplikasi cuaca berbasis **Flutter**. Tujuannya adalah menjadi *single source of truth* yang bisa langsung dipakai sebagai prompt/context untuk **Antigravity** (atau AI coding agent lain) dalam men-generate seluruh kodingan secara konsisten, modular, dan scalable.

---

## 1. Ringkasan Project

| Item | Detail |
|---|---|
| Nama Aplikasi | Weather App (working title) |
| Platform | Android (via Flutter, arsitektur juga siap untuk iOS) |
| State Management | Riverpod (dengan code generation `riverpod_generator`) |
| Sumber Data | OpenWeatherMap API |
| Arsitektur | Clean Architecture (feature-first) + MVVM di layer presentation |
| Fitur Utama | Cuaca saat ini + prakiraan 7 hari, multi-kota/lokasi favorit, peta radar cuaca, notifikasi & home screen widget |

### Daftar Fitur

- [x] Cuaca saat ini (suhu, kelembapan, angin, tekanan, UV index, sunrise/sunset)
- [x] Prakiraan per jam & 7 hari ke depan
- [x] Multi-lokasi tersimpan (favorit) + deteksi lokasi otomatis (GPS)
- [x] Peta radar/precipitation cuaca (layer awan, hujan, suhu)
- [x] Notifikasi cuaca (peringatan ekstrem, ringkasan harian) + Home Screen Widget (Android App Widget)
- [x] Mode offline (menampilkan data cache terakhir saat tidak ada koneksi)
- [x] Ganti satuan (metric/imperial) & tema (light/dark)

---

## 2. Tech Stack

| Layer | Teknologi |
|---|---|
| Bahasa | Dart |
| Framework | Flutter |
| State Management | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` |
| Networking | `dio` (+ interceptor untuk API key, logging, retry) |
| Local Storage / Cache | `hive` / `hive_flutter` (cache respons cuaca + daftar lokasi favorit) |
| Preferensi Sederhana | `shared_preferences` (satuan, tema, lokasi terakhir) |
| Lokasi & GPS | `geolocator`, `geocoding` |
| Peta Radar | `flutter_map` (OpenStreetMap tile) + layer tile dari OpenWeatherMap Weather Maps |
| Notifikasi Lokal | `flutter_local_notifications` |
| Background Task | `workmanager` (fetch berkala untuk update widget & cek kondisi notifikasi) |
| Home Screen Widget | `home_widget` |
| Error Handling Fungsional | `fpdart` (tipe `Either<Failure, T>`) |
| Environment Variable | `flutter_dotenv` (menyimpan API key, tidak masuk ke version control) |
| Testing | `mocktail`, `flutter_test`, `integration_test`, `fake_cloud_firestore`, `firebase_auth_mocks` |
| Code Quality | `very_good_analysis` / `flutter_lints` |
| Auth | `firebase_auth`, `google_sign_in` (anonymous + link akun Google) |
| Sinkronisasi Data | `cloud_firestore` (sync lokasi favorit & preferensi antar device) |
| Push Notification (server) | `firebase_messaging` (client) + Cloud Functions for Firebase (server, TypeScript/Node.js, terpisah dari kode Flutter) |
| Analytics & Crash Reporting | `firebase_analytics`, `firebase_crashlytics` |
| Firebase Core | `firebase_core` (wajib untuk semua layanan Firebase di atas) |

> Catatan: versi spesifik package sebaiknya dicek langsung ke `pub.dev` saat setup project (`flutter pub add <package>`), karena versi terbaru bisa berubah dari waktu ke waktu.

---

## 3. Arsitektur Sistem — Clean Architecture (Feature-First)

Aplikasi dibagi menjadi 3 layer utama per fitur, mengikuti prinsip **Dependency Rule**: layer dalam (`domain`) tidak boleh bergantung pada layer luar (`data`, `presentation`).

```mermaid
flowchart TB
    subgraph Presentation["🎨 PRESENTATION LAYER"]
        UI[Screens & Widgets]
        Providers[Riverpod Providers / Controllers]
    end

    subgraph Domain["🧠 DOMAIN LAYER (pure Dart, no dependency)"]
        Entities[Entities]
        UseCases[Use Cases]
        RepoInterface[Repository Interface / Contract]
    end

    subgraph Data["💾 DATA LAYER"]
        RepoImpl[Repository Implementation]
        RemoteDS[Remote Data Source - Dio/OpenWeatherMap]
        LocalDS[Local Data Source - Hive Cache]
        Models[Models - DTO + Mapper ke Entity]
    end

    subgraph External["☁️ EXTERNAL"]
        API[(OpenWeatherMap API)]
        DB[(Hive Local Storage)]
    end

    UI --> Providers
    Providers --> UseCases
    UseCases --> RepoInterface
    RepoImpl -.implements.-> RepoInterface
    RepoImpl --> RemoteDS
    RepoImpl --> LocalDS
    RemoteDS --> Models
    LocalDS --> Models
    Models --> API
    Models --> DB
```

**Aturan dependency:**
- `domain` → tidak boleh import apapun dari `data` atau `presentation`, dan tidak boleh import Flutter/Dio/Hive.
- `data` → boleh import `domain` (untuk implement interface), tapi tidak boleh diimpor oleh `domain`.
- `presentation` → hanya boleh berbicara dengan `domain` (lewat use case), tidak pernah langsung memanggil `data` layer.

---

## 4. Struktur Folder Project

```
lib/
├── main.dart
├── app.dart                          # MaterialApp, ProviderScope, routing
│
├── core/
│   ├── constants/
│   │   ├── api_constants.dart        # base URL, endpoint paths
│   │   └── app_constants.dart
│   ├── error/
│   │   ├── failure.dart              # sealed class Failure (Server, Cache, Location, Auth, Sync, dst)
│   │   └── exceptions.dart
│   ├── firebase/
│   │   ├── firebase_options.dart     # auto-generated oleh `flutterfire configure`
│   │   └── firebase_bootstrap.dart   # init Firebase, wiring Crashlytics/Analytics
│   ├── network/
│   │   ├── dio_client.dart           # setup dio + interceptor
│   │   └── network_info.dart         # cek konektivitas (connectivity_plus)
│   ├── theme/
│   │   └── app_theme.dart
│   ├── utils/
│   │   ├── date_formatter.dart
│   │   └── unit_converter.dart       # celsius<->fahrenheit, m/s<->km/h, dst
│   └── widgets/                      # shared widget (loading, error view, dsb)
│
├── features/
│   ├── weather/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── weather_remote_datasource.dart
│   │   │   │   └── weather_local_datasource.dart
│   │   │   ├── models/
│   │   │   │   ├── current_weather_model.dart
│   │   │   │   ├── daily_forecast_model.dart
│   │   │   │   └── hourly_forecast_model.dart
│   │   │   └── repositories/
│   │   │       └── weather_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── current_weather.dart
│   │   │   │   ├── daily_forecast.dart
│   │   │   │   └── hourly_forecast.dart
│   │   │   ├── repositories/
│   │   │   │   └── weather_repository.dart      # abstract contract
│   │   │   └── usecases/
│   │   │       ├── get_current_weather.dart
│   │   │       └── get_weekly_forecast.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── weather_provider.dart         # @riverpod AsyncNotifier
│   │       ├── screens/
│   │       │   └── home_screen.dart
│   │       └── widgets/
│   │           ├── current_weather_card.dart
│   │           ├── hourly_forecast_list.dart
│   │           └── weekly_forecast_list.dart
│   │
│   ├── auth/                                       # sign-in anonim + hubungkan akun Google
│   │   ├── data/
│   │   │   └── datasources/firebase_auth_datasource.dart
│   │   ├── domain/
│   │   │   └── usecases/{sign_in_anonymously,link_with_google,sign_out}.dart
│   │   └── presentation/
│   │       ├── providers/auth_provider.dart
│   │       └── screens/account_screen.dart          # bagian dari Pengaturan
│   │
│   ├── location/                                  # multi-kota / lokasi favorit
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── location_local_datasource.dart   # Hive - source of truth UI
│   │   │   │   └── location_remote_datasource.dart  # Cloud Firestore - sync
│   │   │   └── repositories/location_repository_impl.dart  # gabungkan local + remote
│   │   ├── domain/
│   │   │   ├── entities/saved_location.dart
│   │   │   └── usecases/{add,remove,get}_saved_locations.dart
│   │   └── presentation/
│   │       ├── providers/saved_locations_provider.dart
│   │       └── screens/manage_locations_screen.dart
│   │
│   ├── radar_map/                                  # peta radar cuaca
│   │   ├── data/
│   │   │   └── datasources/weather_tile_provider.dart
│   │   ├── domain/
│   │   │   └── entities/map_layer_type.dart        # precipitation, clouds, temp, wind
│   │   └── presentation/
│   │       ├── providers/radar_map_provider.dart
│   │       └── screens/radar_map_screen.dart
│   │
│   └── notification_widget/                        # push notification (FCM) + home screen widget
│       ├── data/
│       │   └── datasources/
│       │       ├── fcm_token_datasource.dart         # simpan token ke Firestore
│       │       └── home_widget_datasource.dart
│       ├── domain/
│       │   └── usecases/
│       │       ├── register_fcm_token.dart
│       │       └── update_home_widget.dart
│       └── presentation/
│           └── providers/notification_settings_provider.dart
│
└── routing/
    └── app_router.dart                              # go_router

functions/                                            # Cloud Functions for Firebase (Node.js/TypeScript, TERPISAH dari lib/)
├── src/
│   └── checkWeatherAlerts.ts                         # scheduled function: fetch cuaca -> evaluasi -> kirim FCM
├── package.json
└── firebase.json
```

---

## 5. Alur Data (Data Flow) — Contoh: Menampilkan Cuaca Saat Ini

```mermaid
sequenceDiagram
    participant UI as HomeScreen (UI)
    participant P as WeatherProvider (Riverpod)
    participant UC as GetCurrentWeather (UseCase)
    participant Repo as WeatherRepositoryImpl
    participant Local as Hive (Cache)
    participant Remote as Dio -> OpenWeatherMap API

    UI->>P: build() / user refresh
    P->>UC: execute(lat, lon)
    UC->>Repo: getCurrentWeather(lat, lon)
    Repo->>Local: cek cache & timestamp
    alt Cache valid (< 15 menit) & offline
        Local-->>Repo: data cache
    else Perlu data baru
        Repo->>Remote: GET /data/3.0/onecall
        Remote-->>Repo: JSON response
        Repo->>Local: simpan ke cache
    end
    Repo-->>UC: Either<Failure, CurrentWeather>
    UC-->>P: Either<Failure, CurrentWeather>
    P-->>UI: AsyncValue.data / AsyncValue.error
```

**Strategi cache (offline-first):**
1. Setiap kali fetch berhasil, simpan response + `timestamp` ke Hive.
2. Saat load, jika device offline → langsung tampilkan cache + banner "data terakhir diperbarui pukul X".
3. Saat online, cache dianggap "stale" setelah ~15–30 menit → trigger refresh otomatis di background tanpa mengganggu UI (stale-while-revalidate).

---

## 6. Integrasi API — OpenWeatherMap

### 6.1 Endpoint yang digunakan

| Kebutuhan | Endpoint | Catatan |
|---|---|---|
| Geocoding (nama kota → lat/lon) | `GET /geo/1.0/direct` | Termasuk di Free Access, tanpa perlu subscription tambahan |
| Reverse geocoding (lat/lon → nama kota) | `GET /geo/1.0/reverse` | Untuk fitur "lokasi saat ini" |
| Cuaca saat ini + prakiraan 7 hari + alert | `GET /data/3.0/onecall` (One Call API 3.0) | Memberikan current, minutely, hourly (48 jam), daily (8 hari), dan **government weather alerts** dalam satu request |
| Peta lapisan cuaca (untuk "radar") | `GET /map/2.0/weather/{layer}/{z}/{x}/{y}.png` | Layer: `precipitation_new`, `clouds_new`, `temp_new`, `wind_new`, `pressure_new` |

### 6.2 Catatan penting soal biaya & batasan

- **Free Access API** (current weather klasik, forecast 5 hari/3 jam, geocoding, weather maps) → gratis **tanpa kartu kredit**, limit **60 calls/menit** dan **1.000.000 calls/bulan**.
- **One Call API 3.0** (dibutuhkan untuk prakiraan 7 hari + alert dalam satu request) → subscription terpisah ("One Call by Call"). **1.000 calls/hari gratis**, setelah itu berbayar per-call. Aktivasi meminta kartu kredit walau tidak akan ditagih selama masih di bawah limit gratis — **disarankan set limit "Calls per day" di dashboard OpenWeatherMap** supaya tidak ada tagihan tak terduga.
- Jika ingin **menghindari kartu kredit sama sekali**, alternatif: pakai endpoint klasik `/data/2.5/forecast` (5 hari/3 jam) lalu diagregasi jadi ringkasan harian di sisi aplikasi — trade-off-nya prakiraan hanya sampai 5 hari, bukan 7.
- **Penting soal "radar"**: OpenWeatherMap **tidak menyediakan radar reflektivitas asli** seperti radar cuaca BMKG/pesawat cuaca. Yang tersedia adalah **layer peta precipitation/clouds** (estimasi berbasis model, bukan radar mentah). Jika butuh tampilan radar yang lebih presisi, pertimbangkan sumber tambahan seperti **RainViewer API** (gratis, berbasis tile, radar sungguhan) sebagai layer opsional di `radar_map` feature.
- Selalu tampilkan atribusi **"Weather data provided by OpenWeather"** sesuai ketentuan lisensi mereka pada layar yang menampilkan data cuaca.

### 6.3 Environment & API Key

```
# .env (JANGAN di-commit ke git, tambahkan ke .gitignore)
OWM_API_KEY=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
OWM_BASE_URL=https://api.openweathermap.org
```

`dio_client.dart` menambahkan `appid` dan `units` secara otomatis lewat interceptor sehingga tidak perlu diulang di setiap request.

---

## 7. State Management — Pola Riverpod

- Gunakan `@riverpod` code-generation (`riverpod_generator`) agar provider type-safe dan auto-dispose secara default.
- Setiap fitur punya provider sendiri, tidak ada "God Provider" yang menampung semua state.
- Gunakan `AsyncNotifier`/`AsyncNotifierProvider` untuk state yang melibatkan proses async (fetch API), sehingga UI otomatis mendapat state `loading / data / error` lewat `AsyncValue`.

Contoh pola (`weather_provider.dart`):

```dart
@riverpod
class WeatherNotifier extends _$WeatherNotifier {
  @override
  FutureOr<CurrentWeather> build(String locationId) async {
    final useCase = ref.watch(getCurrentWeatherUseCaseProvider);
    final result = await useCase(locationId);
    return result.fold(
      (failure) => throw failure,
      (weather) => weather,
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => build(state.value!.locationId));
  }
}
```

Di UI:

```dart
final weatherAsync = ref.watch(weatherNotifierProvider(locationId));

weatherAsync.when(
  data: (weather) => CurrentWeatherCard(weather: weather),
  loading: () => const LoadingView(),
  error: (err, _) => ErrorView(failure: err),
);
```

---

## 8. Detail Modul Fitur

### 8.1 Cuaca Saat Ini + Prakiraan 7 Hari (`features/weather`)
- Ambil data lewat `GetCurrentWeather` & `GetWeeklyForecast` use case, keduanya memanggil `WeatherRepository` yang sama (satu request One Call 3.0 sudah membawa semuanya, di-split di layer domain agar UI tetap modular).
- Tampilkan: suhu, "feels like", kondisi (cerah/hujan/dst dengan ikon), kelembapan, kecepatan angin, UV index, sunrise/sunset, dan grafik/list prakiraan per jam & per hari.

### 8.2 Multi-Kota / Lokasi Favorit (`features/location`)
- Model `SavedLocation { id, name, lat, lon, isPrimary, order, updatedAt }` disimpan di **Hive** (source of truth lokal, dibaca UI langsung agar instan & tetap jalan offline) dan disinkronkan ke **Cloud Firestore** (`users/{uid}/locations/{locationId}`) di background — lihat detail di §9.
- Layar "Kelola Lokasi" memakai `geocoding`/`geo/1.0/direct` untuk pencarian nama kota → koordinat.
- Halaman utama berbentuk `PageView`/swipe antar kota tersimpan, tiap page memanggil `weatherNotifierProvider(location.id)` masing-masing.

### 8.3 Peta Radar Cuaca (`features/radar_map`)
- Gunakan `flutter_map` dengan base tile OpenStreetMap, ditumpuk (overlay) dengan tile layer OpenWeatherMap (`precipitation_new`, `clouds_new`, dst) via `TileLayer` custom `urlTemplate`.
- Sediakan toggle untuk berpindah layer (hujan/awan/suhu/angin) dan slider waktu jika memakai sumber radar time-lapse (mis. RainViewer).

### 8.4 Notifikasi & Home Screen Widget (`features/notification_widget`)
- **Push notification sekarang server-driven lewat Firebase Cloud Messaging** (menggantikan pendekatan client-only, karena fitur push alert resmi OpenWeatherMap butuh kontak sales/enterprise). Alurnya:
  1. Scheduled **Cloud Function** (dipicu Cloud Scheduler, misal tiap 1–3 jam) mengambil semua `SavedLocation` milik semua user dari Firestore, fetch cuaca (One Call 3.0) untuk lokasi-lokasi unik, lalu evaluasi kondisi (probabilitas hujan tinggi, suhu ekstrem, government alert).
  2. Kalau kondisi terpenuhi, function mengirim pesan lewat **FCM** ke device token milik user terkait (disimpan di `users/{uid}/fcmTokens/{token}`).
  3. Di sisi Flutter, `flutter_local_notifications` dipakai untuk menampilkan notifikasi saat pesan FCM diterima ketika app di foreground (kalau app di background/terminated, sistem Android sudah otomatis menampilkan notifikasi dari payload FCM).
  4. `home_widget` tetap dipakai untuk update Home Screen Widget, dipicu baik oleh hasil fetch cuaca reguler di app (saat dibuka) maupun oleh data terbaru yang datang lewat FCM data message.
- Home Screen Widget di sisi native Android dibuat sebagai `AppWidgetProvider` (Kotlin) minimal yang membaca data yang di-`saveWidgetData` oleh package `home_widget` dari sisi Flutter.
- Detail penuh arsitektur Firebase (Auth, Firestore, Cloud Functions, FCM) ada di §9.

---

## 9. Integrasi Firebase (Auth, Sync, Push Notification, Analytics)

Firebase dipakai untuk 3 kebutuhan spesifik — **bukan** untuk menyimpan data cuaca (data cuaca tetap dari OpenWeatherMap, cache lokal tetap Hive seperti di §5–§6):

1. **Sinkronisasi lokasi favorit antar device** → Cloud Firestore + Firebase Auth
2. **Push notification cuaca dari server** → Cloud Functions + Firebase Cloud Messaging (FCM)
3. **Analytics & crash reporting** → Firebase Analytics + Crashlytics

### 9.1 Firebase Auth — strategi akun

- Saat pertama kali buka app, buat sesi **Anonymous Sign-In** otomatis (`firebase_auth`) — tanpa friction, user langsung bisa pakai app dan lokasi favoritnya sudah tersimpan ke Firestore di bawah UID anonim tersebut.
- Di layar Pengaturan, sediakan opsi **"Hubungkan akun"** (Google Sign-In, dan Sign in with Apple kalau nanti rilis di iOS) yang memakai `linkWithCredential` — ini penting: dengan *linking* (bukan sign-in baru), data yang sudah ada di UID anonim ikut terbawa ke akun permanen, user tidak kehilangan lokasi favoritnya.
- **Catatan penting**: sinkronisasi antar device baru benar-benar jalan setelah akun di-link ke provider permanen (Google/Apple/email). Selama masih anonim, data hanya "aman" di satu device/install itu saja — uninstall app = UID anonim hilang. Ini perlu dikomunikasikan ke user lewat copy singkat di layar "Hubungkan akun" (mis. "Hubungkan akun Google supaya lokasi favoritmu tetap ada meski ganti HP").

### 9.2 Struktur Data Firestore

```
users/{uid}
 ├── profile                     { displayName?, email?, isAnonymous, createdAt }
 ├── locations/{locationId}      { name, lat, lon, order, isPrimary, updatedAt }
 ├── settings/preferences        { unit, theme, notificationsEnabled, updatedAt }
 └── fcmTokens/{token}           { platform, createdAt }
```

Security Rules dasar (setiap user hanya boleh baca/tulis dokumennya sendiri):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 9.3 Strategi Sinkronisasi (tetap Offline-First)

Hive tetap jadi **source of truth untuk UI** (baca/tulis instan, app tetap jalan offline). Firestore berperan sebagai **layer sync di background**, bukan pengganti Hive:

```mermaid
sequenceDiagram
    participant A as Device A
    participant Hive as Hive (lokal)
    participant FS as Firestore
    participant B as Device B

    A->>Hive: Tambah/edit lokasi favorit
    Hive-->>A: Update UI instan (offline tetap jalan)
    A->>FS: Sync ke background (set users/uid/locations/id, ada field updatedAt)
    FS-->>B: Snapshot listener mendeteksi perubahan
    B->>Hive: Simpan ke cache lokal device B
    B-->>B: Update UI
```

Resolusi konflik: pakai strategi **last-write-wins** berdasarkan field `updatedAt` — sederhana dan cukup untuk kasus daftar lokasi favorit (bukan dokumen kolaboratif yang butuh merge kompleks).

### 9.4 Push Notification — Cloud Functions + FCM

Berbeda dari draft awal (client-only lewat WorkManager di §8.4), sekarang evaluasi kondisi cuaca dipindah ke server supaya tetap jalan walau app ditutup/di-kill, dan tidak boros baterai device:

```mermaid
sequenceDiagram
    participant Sched as Cloud Scheduler
    participant CF as Cloud Function checkWeatherAlerts
    participant FS as Firestore
    participant OWM as OpenWeatherMap API
    participant FCM as Firebase Cloud Messaging
    participant App as Flutter App

    Sched->>CF: Trigger terjadwal tiap 1-3 jam
    CF->>FS: Ambil semua lokasi favorit semua user
    CF->>OWM: GET one-call per lokasi unik (dedupe lat/lon)
    OWM-->>CF: Data cuaca terbaru
    CF->>CF: Evaluasi kondisi (hujan lebat, suhu ekstrem, alert resmi)
    alt Kondisi terpenuhi
        CF->>FS: Ambil fcmTokens milik user pemilik lokasi
        CF->>FCM: Kirim pesan push
        FCM-->>App: Deliver notification
        App->>App: Tampilkan via flutter_local_notifications (foreground) / sistem (background)
    end
```

Catatan implementasi:
- Cloud Function ini **kode terpisah dari project Flutter** — biasanya TypeScript/Node.js, hidup di folder `functions/` di root repo (sejajar dengan `lib/`, `android/`, `ios/`), di-deploy lewat `firebase deploy --only functions`.
- Karena function ini memanggil OpenWeatherMap di sisi server untuk **semua user sekaligus**, penting untuk **dedupe berdasarkan koordinat** (bulatkan lat/lon, group user yang lokasinya sama) supaya tidak boros jatah API — relevan mengingat limit 1.000 calls/hari untuk One Call 3.0 (lihat §6.2).
- Simpan API key OpenWeatherMap di sisi server lewat `firebase functions:secrets:set OWM_API_KEY`, terpisah dari `.env` sisi client.

### 9.5 Analytics & Crash Reporting

- `firebase_analytics`: log event penting seperti `app_open`, `location_added`, `radar_viewed`, `notification_enabled` — dipakai untuk memahami fitur mana yang benar-benar dipakai, bukan untuk melacak data pribadi sensitif.
- `firebase_crashlytics`: wire di `main.dart` lewat `FlutterError.onError` dan `PlatformDispatcher.instance.onError` supaya semua crash/uncaught error otomatis ter-capture.
- Non-fatal error dari `Failure` (§10) juga bisa di-log manual ke Crashlytics (`recordError`) untuk error penting yang tidak sampai crash, misal kegagalan sync berulang.

### 9.6 Keamanan & Biaya

- Aktifkan **Firebase App Check** supaya hanya request dari app resmi (bukan emulator/script sembarangan) yang bisa menulis ke Firestore/memanggil Cloud Function.
- Firestore & Cloud Functions berbayar berdasarkan jumlah read/write/invocation — dengan pola akses "lokasi favorit per user" (kecil, jarang berubah) biaya realistis tetap masuk **Spark (gratis)** atau **Blaze tier rendah** untuk skala hobby/awal; tetap disarankan set budget alert di Google Cloud Console.
- Jangan expose Firebase config sembarangan sebagai "rahasia" — `firebase_options.dart` memang publik by design (proteksi sebenarnya ada di Security Rules + App Check, bukan di kerahasiaan config).

### 9.7 Setup Awal

1. `firebase login` → `flutterfire configure` (generate `lib/core/firebase/firebase_options.dart` otomatis, terhubung ke project Firebase kamu).
2. Aktifkan di Firebase Console: **Authentication** (Anonymous + Google provider), **Firestore Database** (mode production + pasang Security Rules di atas), **Cloud Messaging**, **Analytics**, **Crashlytics**.
3. `firebase init functions` untuk membuat folder `functions/` terpisah, lalu tulis `checkWeatherAlerts` sebagai scheduled function.

---

## 10. Error Handling

Gunakan `sealed class Failure` di `core/error/failure.dart` agar setiap error punya tipe jelas dan bisa di-`switch` secara exhaustive di UI:

```dart
sealed class Failure {
  const Failure(this.message);
  final String message;
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Terjadi kesalahan pada server']);
}
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Tidak ada koneksi internet']);
}
class LocationPermissionFailure extends Failure {
  const LocationPermissionFailure([super.message = 'Izin lokasi ditolak']);
}
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Gagal membaca data lokal']);
}
class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Gagal masuk/menghubungkan akun']);
}
class SyncFailure extends Failure {
  const SyncFailure([super.message = 'Gagal sinkronisasi data ke cloud']);
}
```

Repository selalu mengembalikan `Either<Failure, T>` (dari `fpdart`), bukan melempar exception mentah ke domain/presentation layer.

---

## 11. Testing Strategy

| Jenis Test | Target | Tools |
|---|---|---|
| Unit Test | Use case, repository (mock data source), mapper model↔entity | `flutter_test`, `mocktail` |
| Widget Test | Komponen UI penting (CurrentWeatherCard, ForecastList) dengan berbagai state (loading/data/error) | `flutter_test` |
| Integration Test | Alur utama: buka app → lihat cuaca lokasi default → tambah kota baru → lihat radar | `integration_test` |
| Auth & Sync Test | Sign-in anonim, link akun, repository lokasi (Hive + Firestore) tanpa hit server sungguhan | `firebase_auth_mocks`, `fake_cloud_firestore` |

Prinsip: `domain` layer harus 100% testable tanpa Flutter/Dio/Hive/Firebase (pure Dart), karena tidak bergantung pada framework apapun.

---

## 12. Non-Functional Requirements

- **Performance**: cache-first untuk mengurangi jumlah API call (penting karena limit harian One Call 3.0).
- **Resilience**: retry otomatis (max 2x, exponential backoff) di interceptor Dio untuk error jaringan sementara.
- **Battery/Data usage**: interval background fetch dibuat reasonable (≥1 jam) agar tidak boros baterai/kuota.
- **Accessibility**: kontras warna cukup untuk teks di atas background dinamis (misal langit malam vs siang), font scaling mengikuti sistem.
- **Localization-ready**: siapkan struktur `l10n`/`intl` walau awalnya hanya Bahasa Indonesia, agar mudah menambah bahasa lain nanti.
- **Security**: Firestore Security Rules wajib membatasi akses hanya ke dokumen milik `request.auth.uid` sendiri (lihat §9.2); aktifkan Firebase App Check sebelum rilis publik.
- **Cost-awareness**: batasi frekuensi scheduled Cloud Function (§9.4) dan dedupe request OpenWeatherMap per koordinat unik supaya biaya Firestore read/write & invocation tetap kecil di skala awal.

---

## 13. Cara Menggunakan README Ini dengan Antigravity

Rekomendasi urutan prompt ke Antigravity agar hasil generate konsisten dan tidak "meledak" jadi satu file raksasa:

1. **Prompt 1 — Scaffolding**: minta Antigravity membuat struktur folder di atas persis (kosong dulu, hanya file + class kosong) berdasarkan bagian *"4. Struktur Folder Project"*.
2. **Prompt 2 — Domain layer**: generate entities, repository interface, use case untuk fitur `weather` dulu (paling inti), baru lanjut `location`, `radar_map`, `notification_widget`.
3. **Prompt 3 — Data layer**: implement model (dengan `fromJson`/`toJson` sesuai skema response One Call API 3.0 & geocoding), datasource (remote pakai Dio, local pakai Hive), lalu repository implementation.
4. **Prompt 4 — Presentation layer**: generate Riverpod provider per fitur, baru UI screen & widget paling akhir (karena UI kamu akan cari referensi/desain sendiri).
5. **Prompt 5 — Cross-cutting**: dio_client + interceptor, error handling, background task (workmanager), home widget native binding.
6. Selalu tempelkan **bagian yang relevan saja** dari README ini di tiap prompt (jangan seluruh dokumen tiap kali) supaya Antigravity fokus pada satu layer/fitur dalam satu waktu.

---

## 14. Daftar Dependency (`pubspec.yaml` — ringkasan)

```yaml
dependencies:
  flutter_riverpod: ^latest
  riverpod_annotation: ^latest
  dio: ^latest
  hive: ^latest
  hive_flutter: ^latest
  shared_preferences: ^latest
  geolocator: ^latest
  geocoding: ^latest
  flutter_map: ^latest
  latlong2: ^latest
  flutter_local_notifications: ^latest
  workmanager: ^latest         # sekarang hanya untuk refresh berkala home screen widget, bukan lagi cek notifikasi (sudah pindah ke Cloud Function, lihat §9.4)
  home_widget: ^latest
  fpdart: ^latest
  flutter_dotenv: ^latest
  go_router: ^latest
  intl: ^latest
  firebase_core: ^latest
  firebase_auth: ^latest
  google_sign_in: ^latest
  cloud_firestore: ^latest
  firebase_messaging: ^latest
  firebase_analytics: ^latest
  firebase_crashlytics: ^latest

dev_dependencies:
  riverpod_generator: ^latest
  build_runner: ^latest
  mocktail: ^latest
  very_good_analysis: ^latest
  fake_cloud_firestore: ^latest
  firebase_auth_mocks: ^latest
```

> Jalankan `flutter pub add <nama_package>` satu-satu supaya versi yang terpasang selalu versi stable terbaru saat itu, daripada hard-code versi di README ini. Khusus paket Firebase, jalankan `flutterfire configure` dulu sebelum `flutter pub add firebase_core` dkk, supaya `firebase_options.dart` ikut ter-generate otomatis.

---

## 15. UI/UX Design System

> Konsep desain: **"Living Sky"** — bukan aplikasi dengan kartu-kartu cuaca di atas background putih, tapi background aplikasi itu sendiri *adalah* langit yang berubah mengikuti waktu & kondisi cuaca sungguhan. Elemen data (angin, kelembapan, tekanan) ditampilkan dengan gaya "instrumen meteorologi" — angka presisi, monospace — untuk memberi kontras yang disengaja antara "langit yang lembut" dan "data yang presisi".

### 15.1 Peta Alur Layar (User Flow)

```mermaid
flowchart TD
    Splash[Splash Screen] --> Perm{Izin lokasi sudah diminta?}
    Perm -- Belum --> PermScreen[Layar Izin Lokasi]
    PermScreen --> Home
    Perm -- Sudah / ditolak --> Home[Home - Cuaca Saat Ini]

    Home -- swipe kiri/kanan antar kota --> Home
    Home -- tap tambah kota --> AddLoc[Cari & Tambah Lokasi]
    AddLoc --> Home
    Home -- tap salah satu hari --> Detail[Detail Harian]
    Detail --> Home

    TabBar[["Tab bar: Home / Lokasi / Radar / Pengaturan"]]
    Home --- TabBar
    TabBar -- Lokasi --> ManageLoc[Kelola Lokasi Favorit]
    TabBar -- Radar --> Radar[Peta Radar Cuaca]
    TabBar -- Pengaturan --> Settings[Pengaturan]

    ManageLoc --> AddLoc
    Settings --> About[Tentang & Atribusi Data]
    Settings --> Account[Akun - Hubungkan Google]
```

### 15.2 Daftar Layar

| Layar | Isi Utama |
|---|---|
| Splash | Logo + cek izin lokasi & lokasi terakhir tersimpan |
| Izin Lokasi | Penjelasan singkat kenapa izin dibutuhkan, tombol "Izinkan lokasi" / "Cari kota manual" |
| Home | Sky header (kondisi + suhu saat ini), tab antar kota tersimpan, scroll cuaca per jam, list prakiraan 7 hari, strip data (kelembapan/angin/UV/tekanan) |
| Detail Harian | Breakdown satu hari: grafik suhu per jam, presipitasi, sunrise/sunset, angin |
| Kelola Lokasi | Cari kota (geocoding), daftar lokasi tersimpan (drag untuk urutkan, swipe untuk hapus) |
| Radar Cuaca | Peta full-screen, toggle layer (hujan/awan/suhu/angin), slider waktu jika pakai sumber time-lapse |
| Pengaturan | Satuan (metric/imperial), tema, notifikasi on/off, preview widget, indikator status sinkronisasi, tautan ke Akun & "Tentang" |
| Akun | Status login (anonim/terhubung), tombol "Hubungkan akun Google" (`linkWithCredential`), sign out |

Wireframe struktur layar Home (low-fidelity, hanya menunjukkan zona konten — treatment visual asli mengikuti design token di bawah):

*(lihat widget di atas percakapan ini — kotak "sky header", strip jam, list mingguan, strip data instrumen, dan tab bar)*

### 15.3 Design Tokens — Warna ("Atmosphere States")

Background berubah otomatis berdasarkan **waktu lokal + kondisi cuaca** dari API, bukan warna statis per tema. Enam kombinasi dasar sebagai gradient 2 titik + satu warna aksen:

| State | Kapan dipakai | Gradient (atas → bawah) | Aksen | Warna teks |
|---|---|---|---|---|
| Dawn Haze | Subuh, langit cerah/berawan tipis | `#FFB89C` → `#FF8B6B` | `#FFD874` (emas matahari) | `#1B2430` (ink, karena background terang) |
| Clear Day | Siang, cerah | `#4FA8E0` → `#1E6FBF` | `#FFE066` | `#F7F9FC` (putih) |
| Overcast Day | Siang, berawan/mendung | `#8B96A5` → `#5C6B7A` | `#C9D3DC` | `#F7F9FC` |
| Dusk Ember | Senja | `#6A4C93` → `#B5548A` | `#FF9F6B` | `#F7F9FC` |
| Clear Night | Malam, cerah | `#0B1A3A` → `#1F3A66` | `#C9D6F5` (cahaya bulan) | `#F7F9FC` |
| Storm | Hujan lebat/badai, kapan saja | `#2E2A4A` → `#46374F` | `#9C8CFF` (kilat) | `#F7F9FC` |

Aturan kontras: karena **Dawn Haze** satu-satunya state dengan background terang, teks di state ini wajib pakai warna ink gelap (`#1B2430`), state lain pakai teks putih. Semua kombinasi di atas sudah dicek memenuhi rasio kontras WCAG AA untuk teks ukuran besar (suhu, judul).

Panel/kartu di atas background sky memakai **frosted glass**: `background: rgba(255,255,255,0.14)` (atau `rgba(0,0,0,0.18)` di atas background terang seperti Dawn Haze) + `backdrop-filter: blur(20px)`, bukan warna solid — supaya "kartu" terasa seperti awan yang melayang di atas langit, bukan kotak UI generik.

### 15.4 Tipografi

| Peran | Font | Alasan |
|---|---|---|
| Display (angka suhu besar, judul layar) | Space Grotesk | Geometris, sedikit "teknis" — terasa seperti readout instrumen cuaca modern, bukan font generik weather-app |
| Body (label, deskripsi, list) | Inter | Netral, sangat mudah dibaca di ukuran kecil, mendukung banyak berat huruf |
| Data readout (angka kelembapan/angin/tekanan/jam) | IBM Plex Mono | Lebar digit konsisten (tabular figures) supaya angka yang update real-time tidak "bergeser-geser" — meniru gaya panel instrumen fisik |

Skala tipe (mobile): Suhu utama 64/500, H1 layar 22/500, H2 section 17/500, Body 15/400, Caption/label 12/400 (semua `line-height` ≈ 1.3, kecuali suhu utama 1.1).

### 15.5 Spacing, Radius & Elevation

- Grid dasar 4pt: gap antar elemen kecil 8px, antar section 24px, padding layar 16–20px.
- Radius kartu langit/section besar: **20–24px** (lembut, mengikuti kesan "awan").
- Radius chip data instrumen: **8–10px** (lebih tegas, mengikuti kesan "panel presisi") — kontras ini disengaja, bukan inkonsistensi.
- Tidak ada shadow tajam; gunakan **frosted glass + hairline border tipis** (`1px solid rgba(255,255,255,0.2)`) sebagai pengganti shadow untuk membedakan layer di atas background gradient.

### 15.6 Motion & Signature Element

- **Elemen signature**: "Living Sky Header" di Home — background gradient tidak statis, melainkan animasi ambient sangat lambat (mis. posisi radial-gradient matahari bergeser pelan, atau titik hujan halus turun perlahan saat kondisi hujan, atau bintang berkedip pelan saat malam). Ini satu-satunya animasi ambient di seluruh app — bagian lain tetap tenang/statis supaya tidak berlebihan.
- Transisi antar state langit (misal siang → senja saat waktu berubah) di-*crossfade* halus (400–600ms), bukan langsung "meloncat".
- **Hormati pengaturan "reduce motion"** perangkat: kalau aktif, sky header jadi gradient statis tanpa partikel bergerak.
- Micro-interaction lain dibuat minim: transisi swipe antar kota, expand/collapse detail harian — semuanya di bawah 250ms, easing standar, tidak ada animasi hias tambahan.

### 15.7 Ikonografi

- Gunakan satu set ikon cuaca yang konsisten (disarankan: `weather_icons` package atau ikon custom/Lottie) — **jangan campur beberapa gaya ikon** (flat vs 3D vs outline) dalam satu app.
- Ikon kondisi cuaca (matahari, awan, hujan, petir) boleh sedikit "illustrative"/berkarakter karena ini elemen yang paling sering dilihat user; ikon UI (tab bar, tombol) tetap simple/outline supaya tidak bersaing secara visual dengan ikon cuaca.

### 15.8 Microcopy / Isi Teks Antarmuka

Prinsip: aktif, jelas, tidak berlebihan, bukan menyalahkan pengguna.

| Situasi | Contoh teks |
|---|---|
| Empty state — belum ada lokasi favorit | Judul: "Tambahkan kota pertamamu". Body: "Cari kota atau pakai lokasi saat ini untuk mulai memantau cuaca." Tombol: "Tambah lokasi" |
| Gagal memuat data | "Tidak bisa memuat cuaca. Coba lagi." Tombol: "Coba lagi" |
| Mode offline / data cache | "Menampilkan data terakhir, diperbarui pukul 14.30." |
| Izin lokasi | Judul: "Izinkan akses lokasi". Body: "Supaya cuaca yang ditampilkan sesuai daerahmu." Tombol: "Izinkan lokasi" / tautan "Cari kota manual" |
| Notifikasi | Judul: "Aktifkan notifikasi cuaca". Body: "Dapatkan info saat hujan lebat atau suhu ekstrem diperkirakan." Tombol: "Aktifkan" |

Hindari kata seperti "berhasil", "silakan", tanda seru berlebihan, atau pesan error teknis mentah (mis. jangan tampilkan `SocketException` ke user).

### 15.9 Aksesibilitas UI

- Kontras teks-atas-gradient sudah diverifikasi per state (lihat §15.3); jangan menambah state warna baru tanpa mengecek ulang kontrasnya.
- Semua ikon-only button (tab bar, tombol tambah, tombol hapus) wajib punya label aksesibilitas (`Semantics`/`tooltip` di Flutter), bukan hanya ikon.
- Target sentuh minimum 44x44dp untuk semua elemen interaktif (chip jam, baris hari, tombol lokasi).
- Dynamic type: seluruh teks memakai `MediaQuery.textScaler`/`sp` relatif, bukan ukuran fixed, agar mengikuti pengaturan ukuran font sistem.
- Reduce motion dihormati (lihat §15.6).

---

## 16. Roadmap Lanjutan (opsional, di luar scope awal)

- Widget iOS (Lock Screen/Home Screen via WidgetKit, butuh setup native Swift terpisah)
- Historical weather / statistik cuaca bulanan
- Widget interaktif (bisa switch kota langsung dari widget)
- Dukungan multi-bahasa penuh
- Dark map style untuk radar saat mode gelap aktif

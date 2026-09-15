import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'features/settings/presentation/providers/settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load Environment Variables (.env)
  try {
    await dotenv.load(fileName: '.env');
  } catch (e, st) {
    // Gagal di sini artinya .env belum terdaftar di bagian `assets:` pubspec,
    // atau filenya memang tidak ada. Dulu ini cuma di-print, sehingga app
    // tetap jalan tapi setiap akses dotenv.env melempar NotInitializedError
    // di tengah UI — gejalanya jauh dari penyebabnya.
    if (kDebugMode) {
      Error.throwWithStackTrace(
        StateError(
          'Gagal memuat .env. Pastikan file .env ada di root project DAN '
          'terdaftar di pubspec.yaml bagian flutter > assets.\n'
          'Penyebab asli: $e',
        ),
        st,
      );
    }
    debugPrint('Dotenv load gagal, fitur cuaca tidak akan berfungsi: $e');
  }

  // DateFormatter memakai locale 'id_ID'; tanpa ini `intl` melempar
  // LocaleDataException begitu ada tanggal yang diformat. Selama prakiraan
  // mingguan masih kosong bug ini tak terlihat, karena tidak ada yang diformat.
  await initializeDateFormatting('id_ID', null);

  // Initialize Hive Local Storage
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.hiveBoxLocations);
  await Hive.openBox(AppConstants.hiveBoxWeatherCache);

  // Initialize Firebase Services (Auth, Firestore, Crashlytics, Analytics)
  await FirebaseBootstrap.init();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const WeatherApp(),
    ),
  );
}

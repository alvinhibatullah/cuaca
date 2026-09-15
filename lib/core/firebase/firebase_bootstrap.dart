import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';

/// Inisialisasi Firebase + memastikan ada sesi anonim (README §9.1).
///
/// Prinsip penanganan error di sini: **salah konfigurasi harus berisik saat
/// debug, tapi tidak boleh menjatuhkan app milik user di release.** App ini
/// offline-first (Hive sebagai source of truth, §9.3), jadi tanpa Firebase pun
/// cuaca dan lokasi tersimpan tetap bisa dibuka — yang hilang cuma sinkronisasi.
class FirebaseBootstrap {
  /// Apakah Firebase benar-benar siap dipakai.
  ///
  /// Dibutuhkan karena `FirebaseAuth.instance` dan `FirebaseFirestore.instance`
  /// melempar `[core/no-app]` bila init gagal. Tanpa penjaga ini, satu
  /// kegagalan Firebase menjatuhkan seluruh UI jadi layar kosong — padahal
  /// cuaca sendiri tidak butuh Firebase sama sekali.
  static bool isReady = false;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e, st) {
      // Config salah/ketinggalan = bug developer, bukan kondisi runtime yang
      // wajar. Dulu error ini cuma di-print, sehingga app tampak normal
      // padahal Firebase mati total.
      if (kDebugMode) {
        Error.throwWithStackTrace(
          StateError(
            'Firebase gagal diinisialisasi. Cek firebase_options.dart dan '
            'android/app/google-services.json — keduanya harus berasal dari '
            'project yang sama.\nPenyebab asli: $e',
          ),
          st,
        );
      }
      debugPrint('Firebase init gagal, fitur cloud dinonaktifkan: $e');
      return;
    }

    isReady = true;
    await _ensureAnonymousSession();
  }

  /// Tanpa UID, seluruh tulisan ke Firestore ditolak Security Rules
  /// (`request.auth != null`), dan kegagalannya tidak terlihat di UI.
  static Future<void> _ensureAnonymousSession() async {
    if (FirebaseAuth.instance.currentUser != null) return;

    try {
      await FirebaseAuth.instance.signInAnonymously();
    } on FirebaseAuthException catch (e, st) {
      // Provider Anonymous belum diaktifkan di Console — murni salah setup,
      // dan tanpa ini sinkronisasi tidak akan pernah jalan.
      if (e.code == 'operation-not-allowed' && kDebugMode) {
        Error.throwWithStackTrace(
          StateError(
            'Anonymous sign-in ditolak. Aktifkan provider Anonymous di '
            'Firebase Console > Authentication > Sign-in method.',
          ),
          st,
        );
      }
      // Offline saat pertama buka app itu wajar — sesi anonim akan dibuat
      // ulang pada percobaan berikutnya, dan app tetap jalan dari cache Hive.
      debugPrint('Anonymous sign-in gagal (${e.code}), sync ditunda: ${e.message}');
    }
  }
}

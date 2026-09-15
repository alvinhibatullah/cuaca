import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/saved_location.dart';

/// Deteksi lokasi perangkat lewat GPS, lalu diterjemahkan jadi nama kota.
///
/// Menggantikan alur lama "ketik nama kota" yang mengambil tebakan pertama
/// geocoder tanpa konfirmasi — koordinat dari GPS tidak bisa salah kota.
abstract class DeviceLocationDataSource {
  /// Id tetap agar posisi terkini selalu menimpa entri yang sama di Hive,
  /// bukan menumpuk jadi puluhan baris tiap app dibuka.
  static const String currentLocationId = 'current_gps';

  Future<SavedLocation> getCurrentLocation();
}

class DeviceLocationDataSourceImpl implements DeviceLocationDataSource {
  @override
  Future<SavedLocation> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationPermissionException(
        'Layanan lokasi perangkat mati. Nyalakan GPS untuk melihat cuaca di sekitarmu.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationPermissionException(
        'Izin lokasi diblokir permanen. Aktifkan lewat Pengaturan aplikasi.',
      );
    }
    if (permission == LocationPermission.denied) {
      throw LocationPermissionException(
        'Izin lokasi ditolak. Cuaca tidak bisa disesuaikan dengan posisimu.',
      );
    }

    final position = await _resolvePosition();

    return SavedLocation(
      id: DeviceLocationDataSource.currentLocationId,
      name: await _resolveCityName(position.latitude, position.longitude),
      lat: position.latitude,
      lon: position.longitude,
      isPrimary: true,
      // Daftar disortir `order` menaik; -1 menjamin posisi terkini selalu
      // jadi halaman pertama, di depan kota tersimpan mana pun.
      order: -1,
      updatedAt: DateTime.now(),
    );
  }

  /// Mengambil posisi dengan jaring pengaman berlapis.
  ///
  /// Fix GPS baru bisa lama atau tidak pernah datang — di dalam ruangan, di
  /// perangkat tanpa sinyal, atau di emulator. Karena itu batas waktunya pendek
  /// lalu jatuh ke posisi terakhir yang diketahui, yang untuk keperluan cuaca
  /// tingkat kota hampir selalu masih relevan.
  Future<Position> _resolvePosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium, // cukup untuk cuaca tingkat kota
        timeLimit: const Duration(seconds: 8),
      );
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
      throw LocationPermissionException(
        'Belum bisa memastikan posisimu. Pastikan GPS menyala lalu coba lagi.',
      );
    }
  }

  /// Reverse geocoding hanya untuk label yang enak dibaca. Kegagalannya tidak
  /// boleh membatalkan apa pun — koordinatnya sendiri sudah cukup untuk
  /// mengambil data cuaca.
  Future<String> _resolveCityName(double lat, double lon) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isEmpty) return 'Lokasi Saat Ini';

      final p = placemarks.first;
      final candidates = [
        p.locality, // kota/kabupaten
        p.subAdministrativeArea,
        p.administrativeArea, // provinsi
      ];
      for (final c in candidates) {
        if (c != null && c.trim().isNotEmpty) return c.trim();
      }
      return 'Lokasi Saat Ini';
    } catch (_) {
      return 'Lokasi Saat Ini';
    }
  }
}

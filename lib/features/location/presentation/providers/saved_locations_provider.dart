import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/device_location_datasource.dart';
import '../../data/datasources/location_local_datasource.dart';
import '../../data/datasources/location_remote_datasource.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../domain/entities/saved_location.dart';

final locationLocalDataSourceProvider = Provider<LocationLocalDataSource>((ref) {
  final box = Hive.box(AppConstants.hiveBoxLocations);
  return LocationLocalDataSourceImpl(box);
});

final locationRemoteDataSourceProvider = Provider<LocationRemoteDataSource>((ref) {
  return LocationRemoteDataSourceImpl();
});

final deviceLocationDataSourceProvider = Provider<DeviceLocationDataSource>((ref) {
  return DeviceLocationDataSourceImpl();
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepositoryImpl(
    localDataSource: ref.watch(locationLocalDataSourceProvider),
    remoteDataSource: ref.watch(locationRemoteDataSourceProvider),
    deviceLocationDataSource: ref.watch(deviceLocationDataSourceProvider),
  );
});

class SavedLocationsNotifier extends StateNotifier<AsyncValue<List<SavedLocation>>> {
  final LocationRepository repository;

  /// Dibaca saat operasi berlangsung, bukan sekali di konstruktor — UID bisa
  /// berubah (sesi anonim baru selesai dibuat, atau akun di-link ke Google).
  final String? Function() readCurrentUid;

  /// Kenapa GPS gagal (izin ditolak / layanan mati), untuk ditampilkan sebagai
  /// ajakan di UI. Null berarti deteksi berhasil atau belum dijalankan.
  Failure? gpsFailure;

  SavedLocationsNotifier(this.repository, this.readCurrentUid)
      : super(const AsyncValue.loading()) {
    initialize();
  }

  /// Tampilkan dulu apa yang sudah ada, baru kejar GPS.
  ///
  /// Menunggu fix GPS sebelum menggambar apa pun membuat app tertahan di layar
  /// loading sampai puluhan detik — bertentangan dengan prinsip offline-first
  /// (§5) yang mengharuskan data lokal tampil seketika.
  Future<void> initialize() async {
    await loadSavedLocations();
    await refreshCurrentLocation();
  }

  /// Deteksi GPS; daftar dimuat ulang hanya bila posisinya benar-benar didapat,
  /// sehingga lokasi terkini naik ke halaman pertama tanpa mengedipkan UI saat
  /// gagal.
  Future<void> refreshCurrentLocation() async {
    final gps = await repository.detectCurrentLocation(userId: readCurrentUid());
    gpsFailure = gps.fold((failure) => failure, (_) => null);
    if (gpsFailure == null) {
      await loadSavedLocations();
    } else {
      // Pancing rebuild agar ajakan "coba lagi" muncul, tanpa mengubah data.
      state = AsyncValue.data(state.valueOrNull ?? const []);
    }
  }

  Future<void> loadSavedLocations() async {
    state = const AsyncValue.loading();
    final result = await repository.getSavedLocations();
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (locations) => state = AsyncValue.data(locations),
    );
  }

  Future<void> addLocation(SavedLocation location, {String? userId}) async {
    final result = await repository.addSavedLocation(
      location,
      userId: userId ?? readCurrentUid(),
    );
    result.fold(
      (failure) => null,
      (_) => loadSavedLocations(),
    );
  }

  Future<void> removeLocation(String locationId, {String? userId}) async {
    final result = await repository.removeSavedLocation(
      locationId,
      userId: userId ?? readCurrentUid(),
    );
    result.fold(
      (failure) => null,
      (_) => loadSavedLocations(),
    );
  }
}

final savedLocationsProvider =
    StateNotifierProvider<SavedLocationsNotifier, AsyncValue<List<SavedLocation>>>((ref) {
  return SavedLocationsNotifier(
    ref.watch(locationRepositoryProvider),
    // Tanpa ini userId selalu null dan sync ke Firestore tidak pernah jalan.
    // Dijaga isReady: kalau Firebase gagal init, membaca currentUser melempar
    // [core/no-app] dan menjatuhkan seluruh layar jadi kosong.
    () => FirebaseBootstrap.isReady
        ? ref.read(firebaseAuthDataSourceProvider).currentUser?.uid
        : null,
  );
});

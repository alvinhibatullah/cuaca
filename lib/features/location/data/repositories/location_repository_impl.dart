import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../datasources/device_location_datasource.dart';
import '../datasources/location_local_datasource.dart';
import '../datasources/location_remote_datasource.dart';
import '../../domain/entities/saved_location.dart';

abstract class LocationRepository {
  Future<Either<Failure, List<SavedLocation>>> getSavedLocations();
  Future<Either<Failure, SavedLocation>> detectCurrentLocation({String? userId});
  Future<Either<Failure, Unit>> addSavedLocation(SavedLocation location, {String? userId});
  Future<Either<Failure, Unit>> removeSavedLocation(String locationId, {String? userId});
  Future<Either<Failure, Unit>> syncCloudLocations(String userId);
}

class LocationRepositoryImpl implements LocationRepository {
  final LocationLocalDataSource localDataSource;
  final LocationRemoteDataSource remoteDataSource;
  final DeviceLocationDataSource deviceLocationDataSource;

  LocationRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.deviceLocationDataSource,
  });

  @override
  Future<Either<Failure, List<SavedLocation>>> getSavedLocations() async {
    try {
      final list = await localDataSource.getSavedLocations();
      if (list.isEmpty) {
        // Jaring pengaman terakhir: dipakai hanya kalau GPS ditolak/mati dan
        // belum pernah ada lokasi tersimpan, supaya app tidak membuka layar
        // kosong tanpa penjelasan.
        final fallback = SavedLocation(
          id: 'jakarta_default',
          name: 'Jakarta',
          lat: -6.2088,
          lon: 106.8456,
          isPrimary: true,
          order: 0,
          updatedAt: DateTime.now(),
        );
        await localDataSource.saveLocation(fallback);
        return Right([fallback]);
      }
      return Right(list);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SavedLocation>> detectCurrentLocation({String? userId}) async {
    final SavedLocation current;
    try {
      current = await deviceLocationDataSource.getCurrentLocation();
    } on LocationPermissionException catch (e) {
      return Left(LocationPermissionFailure(e.message));
    } catch (e) {
      return Left(LocationPermissionFailure('Gagal membaca lokasi perangkat: $e'));
    }

    try {
      await localDataSource.saveLocation(current);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }

    await _bestEffortSync(
      userId,
      'lokasi GPS',
      (uid) => remoteDataSource.syncLocationToCloud(uid, current),
    );
    return Right(current);
  }

  /// Hive adalah source of truth untuk UI (§9.3); Firestore cuma layer sync.
  /// Jadi kegagalan cloud **tidak boleh** membatalkan operasi yang secara lokal
  /// sudah berhasil — user tetap melihat perubahannya dan tetap jalan offline.
  Future<void> _bestEffortSync(
    String? userId,
    String action,
    Future<void> Function(String uid) operation,
  ) async {
    if (userId == null || userId.isEmpty) return;
    try {
      await operation(userId);
    } catch (e) {
      debugPrint('Sync lokasi ($action) gagal, data lokal tetap aman: $e');
    }
  }

  @override
  Future<Either<Failure, Unit>> addSavedLocation(SavedLocation location, {String? userId}) async {
    try {
      await localDataSource.saveLocation(location);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
    await _bestEffortSync(
      userId,
      'tambah',
      (uid) => remoteDataSource.syncLocationToCloud(uid, location),
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeSavedLocation(String locationId, {String? userId}) async {
    try {
      await localDataSource.removeLocation(locationId);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
    await _bestEffortSync(
      userId,
      'hapus',
      (uid) => remoteDataSource.deleteLocationFromCloud(uid, locationId),
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> syncCloudLocations(String userId) async {
    try {
      final cloudLocations = await remoteDataSource.fetchLocationsFromCloud(userId);
      if (cloudLocations.isNotEmpty) {
        await localDataSource.saveAllLocations(cloudLocations);
      }
      return const Right(unit);
    } catch (e) {
      return Left(SyncFailure(e.toString()));
    }
  }
}

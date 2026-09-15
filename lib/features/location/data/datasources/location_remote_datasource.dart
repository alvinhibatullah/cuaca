import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/saved_location.dart';

/// Akses Firestore untuk lokasi favorit (`users/{uid}/locations/{id}`, §9.2).
///
/// Datasource ini sengaja **tidak menelan error** — kegagalan dibiarkan naik ke
/// repository, yang memegang kebijakan offline-first. Sebelumnya semua `catch`
/// di sini kosong, sehingga sync bisa gagal terus-menerus tanpa jejak apa pun.
abstract class LocationRemoteDataSource {
  Future<void> syncLocationToCloud(String uid, SavedLocation location);
  Future<void> deleteLocationFromCloud(String uid, String locationId);
  Future<List<SavedLocation>> fetchLocationsFromCloud(String uid);
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final FirebaseFirestore? _injected;

  LocationRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _injected = firestore;

  // Lazy dengan alasan yang sama seperti FirebaseAuth: bila Firebase gagal
  // init, konstruktor tidak boleh ikut melempar.
  FirebaseFirestore get firestore => _injected ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _locations(String uid) =>
      firestore.collection('users').doc(uid).collection('locations');

  @override
  Future<void> syncLocationToCloud(String uid, SavedLocation location) {
    return _locations(uid).doc(location.id).set(
          location.toJson(),
          SetOptions(merge: true),
        );
  }

  @override
  Future<void> deleteLocationFromCloud(String uid, String locationId) {
    return _locations(uid).doc(locationId).delete();
  }

  @override
  Future<List<SavedLocation>> fetchLocationsFromCloud(String uid) async {
    final snapshot = await _locations(uid).orderBy('order').get();
    return snapshot.docs.map((doc) => SavedLocation.fromJson(doc.data())).toList();
  }
}

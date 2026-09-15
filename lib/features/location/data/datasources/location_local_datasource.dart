import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/saved_location.dart';

abstract class LocationLocalDataSource {
  Future<List<SavedLocation>> getSavedLocations();
  Future<void> saveLocation(SavedLocation location);
  Future<void> removeLocation(String locationId);
  Future<void> saveAllLocations(List<SavedLocation> locations);
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  final Box locationBox;

  LocationLocalDataSourceImpl(this.locationBox);

  static Future<LocationLocalDataSourceImpl> init() async {
    final box = await Hive.openBox(AppConstants.hiveBoxLocations);
    return LocationLocalDataSourceImpl(box);
  }

  @override
  Future<List<SavedLocation>> getSavedLocations() async {
    final List<SavedLocation> list = [];
    for (var i = 0; i < locationBox.length; i++) {
      final raw = locationBox.getAt(i);
      if (raw != null) {
        final Map<String, dynamic> map = jsonDecode(raw as String);
        list.add(SavedLocation.fromJson(map));
      }
    }
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  @override
  Future<void> saveLocation(SavedLocation location) async {
    await locationBox.put(location.id, jsonEncode(location.toJson()));
  }

  @override
  Future<void> removeLocation(String locationId) async {
    await locationBox.delete(locationId);
  }

  @override
  Future<void> saveAllLocations(List<SavedLocation> locations) async {
    await locationBox.clear();
    for (final loc in locations) {
      await locationBox.put(loc.id, jsonEncode(loc.toJson()));
    }
  }
}

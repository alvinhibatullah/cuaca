import 'dart:convert';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/current_weather_model.dart';

abstract class WeatherLocalDataSource {
  Future<void> cacheCurrentWeather(CurrentWeatherModel weather);
  Future<CurrentWeatherModel?> getCachedCurrentWeather(String locationId);
  Future<void> cacheRawOneCallData(String locationId, Map<String, dynamic> data);
  Future<Map<String, dynamic>?> getCachedRawOneCallData(String locationId);
}

class WeatherLocalDataSourceImpl implements WeatherLocalDataSource {
  final Box cacheBox;

  WeatherLocalDataSourceImpl(this.cacheBox);

  static Future<WeatherLocalDataSourceImpl> init() async {
    final box = await Hive.openBox(AppConstants.hiveBoxWeatherCache);
    return WeatherLocalDataSourceImpl(box);
  }

  @override
  Future<void> cacheCurrentWeather(CurrentWeatherModel weather) async {
    try {
      await cacheBox.put(
        'current_${weather.locationId}',
        jsonEncode(weather.toJson()),
      );
    } catch (e) {
      throw CacheException('Failed to write weather to Hive cache');
    }
  }

  @override
  Future<CurrentWeatherModel?> getCachedCurrentWeather(String locationId) async {
    try {
      final rawStr = cacheBox.get('current_$locationId');
      if (rawStr == null) return null;
      final map = jsonDecode(rawStr) as Map<String, dynamic>;
      return CurrentWeatherModel.fromCacheJson(map);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> cacheRawOneCallData(String locationId, Map<String, dynamic> data) async {
    try {
      await cacheBox.put('raw_onecall_$locationId', jsonEncode(data));
      await cacheBox.put('timestamp_$locationId', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      throw CacheException('Failed to write raw weather cache');
    }
  }

  @override
  Future<Map<String, dynamic>?> getCachedRawOneCallData(String locationId) async {
    try {
      final rawStr = cacheBox.get('raw_onecall_$locationId');
      if (rawStr == null) return null;
      return jsonDecode(rawStr) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }
}

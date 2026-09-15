import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';

abstract class WeatherRemoteDataSource {
  Future<Map<String, dynamic>> getOneCallWeather({
    required double lat,
    required double lon,
  });

  Future<Map<String, dynamic>> getCurrentWeatherClassic({
    required double lat,
    required double lon,
  });

  Future<Map<String, dynamic>> getForecast5Day({
    required double lat,
    required double lon,
  });
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;

  WeatherRemoteDataSourceImpl(this.dio);

  @override
  Future<Map<String, dynamic>> getOneCallWeather({
    required double lat,
    required double lon,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.oneCall,
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'exclude': 'minutely',
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      // Fallback to classic endpoints if OneCall is unauthorized or limited
      if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
        return getCurrentWeatherClassic(lat: lat, lon: lon);
      }
      throw ServerException(
        e.response?.statusMessage ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> getCurrentWeatherClassic({
    required double lat,
    required double lon,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.currentWeather,
        queryParameters: {
          'lat': lat,
          'lon': lon,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.statusMessage ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<Map<String, dynamic>> getForecast5Day({
    required double lat,
    required double lon,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.forecast5Day,
        queryParameters: {
          'lat': lat,
          'lon': lon,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.statusMessage ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    }
  }
}

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/network_info.dart';
import '../../data/datasources/weather_local_datasource.dart';
import '../../data/datasources/weather_remote_datasource.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/daily_forecast.dart';
import '../../domain/entities/hourly_forecast.dart';
import '../../domain/usecases/get_current_weather.dart';
import '../../domain/usecases/get_weekly_forecast.dart';

// Dependencies Providers
final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final networkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfoImpl(Connectivity()),
);

final weatherRemoteDataSourceProvider = Provider<WeatherRemoteDataSource>(
  (ref) => WeatherRemoteDataSourceImpl(ref.watch(dioClientProvider).dio),
);

final weatherLocalDataSourceProvider = Provider<WeatherLocalDataSource>((ref) {
  final box = Hive.box(AppConstants.hiveBoxWeatherCache);
  return WeatherLocalDataSourceImpl(box);
});

final weatherRepositoryProvider = Provider<WeatherRepositoryImpl>((ref) {
  return WeatherRepositoryImpl(
    remoteDataSource: ref.watch(weatherRemoteDataSourceProvider),
    localDataSource: ref.watch(weatherLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getCurrentWeatherUseCaseProvider = Provider<GetCurrentWeather>((ref) {
  return GetCurrentWeather(ref.watch(weatherRepositoryProvider));
});

final getWeeklyForecastUseCaseProvider = Provider<GetWeeklyForecast>((ref) {
  return GetWeeklyForecast(ref.watch(weatherRepositoryProvider));
});

// Family Parameter for Location (lat, lon, id, name)
class LocationParams {
  final double lat;
  final double lon;
  final String locationId;
  final String locationName;

  const LocationParams({
    required this.lat,
    required this.lon,
    required this.locationId,
    required this.locationName,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationParams &&
          runtimeType == other.runtimeType &&
          lat == other.lat &&
          lon == other.lon &&
          locationId == other.locationId;

  @override
  int get hashCode => lat.hashCode ^ lon.hashCode ^ locationId.hashCode;
}

// Current Weather State Notifier
final currentWeatherProvider = FutureProvider.family<CurrentWeather, LocationParams>((ref, params) async {
  final useCase = ref.watch(getCurrentWeatherUseCaseProvider);
  final result = await useCase(
    lat: params.lat,
    lon: params.lon,
    locationId: params.locationId,
    locationName: params.locationName,
  );

  return result.fold(
    (failure) => throw failure,
    (weather) => weather,
  );
});

// Hourly Forecast State Notifier
final hourlyForecastProvider = FutureProvider.family<List<HourlyForecast>, LocationParams>((ref, params) async {
  final repo = ref.watch(weatherRepositoryProvider);
  final result = await repo.getHourlyForecast(lat: params.lat, lon: params.lon);
  return result.fold(
    (failure) => throw failure,
    (forecast) => forecast,
  );
});

// Weekly Forecast State Notifier
final weeklyForecastProvider = FutureProvider.family<List<DailyForecast>, LocationParams>((ref, params) async {
  final useCase = ref.watch(getWeeklyForecastUseCaseProvider);
  final result = await useCase(lat: params.lat, lon: params.lon);
  return result.fold(
    (failure) => throw failure,
    (forecast) => forecast,
  );
});

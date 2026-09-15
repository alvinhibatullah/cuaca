import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/current_weather.dart';
import '../../domain/entities/daily_forecast.dart';
import '../../domain/entities/hourly_forecast.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_local_datasource.dart';
import '../datasources/weather_remote_datasource.dart';
import '../models/current_weather_model.dart';
import '../models/daily_forecast_model.dart';
import '../models/hourly_forecast_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;
  final WeatherLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  WeatherRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, CurrentWeather>> getCurrentWeather({
    required double lat,
    required double lon,
    required String locationId,
    required String locationName,
  }) async {
    final isConnected = await networkInfo.isConnected;

    if (isConnected) {
      try {
        final remoteData = await remoteDataSource.getOneCallWeather(lat: lat, lon: lon);
        final currentWeatherModel = CurrentWeatherModel.fromJson(
          remoteData,
          locationId: locationId,
          locationName: locationName,
        );

        await localDataSource.cacheCurrentWeather(currentWeatherModel);
        await localDataSource.cacheRawOneCallData(locationId, remoteData);

        return Right(currentWeatherModel);
      } catch (e) {
        // Fallback to cache if remote request fails
        final cached = await localDataSource.getCachedCurrentWeather(locationId);
        if (cached != null) {
          return Right(cached);
        }
        return Left(ServerFailure(e.toString()));
      }
    } else {
      // Device is offline
      final cached = await localDataSource.getCachedCurrentWeather(locationId);
      if (cached != null) {
        return Right(cached);
      }
      return const Left(NetworkFailure('Tidak ada koneksi internet dan tidak ada cache tersimpan'));
    }
  }

  @override
  Future<Either<Failure, List<HourlyForecast>>> getHourlyForecast({
    required double lat,
    required double lon,
  }) async {
    final isConnected = await networkInfo.isConnected;

    if (isConnected) {
      try {
        final remoteData = await remoteDataSource.getOneCallWeather(lat: lat, lon: lon);
        final oneCallHourly = remoteData['hourly'] as List<dynamic>? ?? const [];
        if (oneCallHourly.isNotEmpty) {
          return Right(
            oneCallHourly
                .map((item) => HourlyForecastModel.fromJson(item))
                .take(24)
                .toList(),
          );
        }

        // One Call 3.0 butuh langganan terpisah; saat 401 datasource jatuh ke
        // endpoint cuaca-saat-ini yang tidak punya blok `hourly`. Dulu kasus
        // ini mengembalikan list kosong tanpa error, sehingga UI merender ruang
        // hampa. Sekarang ambil dari /data/2.5/forecast yang gratis.
        final classic = await remoteDataSource.getForecast5Day(lat: lat, lon: lon);
        final slots = classic['list'] as List<dynamic>? ?? const [];
        return Right(
          slots.map((item) => HourlyForecastModel.fromJson(item)).take(24).toList(),
        );
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('Tidak ada koneksi internet untuk memuat prakiraan jam'));
    }
  }

  @override
  Future<Either<Failure, List<DailyForecast>>> getWeeklyForecast({
    required double lat,
    required double lon,
  }) async {
    final isConnected = await networkInfo.isConnected;

    if (isConnected) {
      try {
        final remoteData = await remoteDataSource.getOneCallWeather(lat: lat, lon: lon);
        final oneCallDaily = remoteData['daily'] as List<dynamic>? ?? const [];
        if (oneCallDaily.isNotEmpty) {
          return Right(
            oneCallDaily
                .map((item) => DailyForecastModel.fromJson(item))
                .take(7)
                .toList(),
          );
        }

        // Tanpa One Call 3.0 hanya tersedia 5 hari/3 jam, jadi ringkasan
        // hariannya dihitung sendiri (§6.2). Hasilnya 5-6 hari, bukan 7.
        final classic = await remoteDataSource.getForecast5Day(lat: lat, lon: lon);
        final slots = classic['list'] as List<dynamic>? ?? const [];
        return Right(DailyForecastModel.aggregateFrom3Hourly(slots));
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure('Tidak ada koneksi internet untuk memuat prakiraan mingguan'));
    }
  }
}

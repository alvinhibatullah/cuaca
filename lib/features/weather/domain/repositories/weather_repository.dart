import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../entities/current_weather.dart';
import '../entities/daily_forecast.dart';
import '../entities/hourly_forecast.dart';

abstract class WeatherRepository {
  Future<Either<Failure, CurrentWeather>> getCurrentWeather({
    required double lat,
    required double lon,
    required String locationId,
    required String locationName,
  });

  Future<Either<Failure, List<HourlyForecast>>> getHourlyForecast({
    required double lat,
    required double lon,
  });

  Future<Either<Failure, List<DailyForecast>>> getWeeklyForecast({
    required double lat,
    required double lon,
  });
}

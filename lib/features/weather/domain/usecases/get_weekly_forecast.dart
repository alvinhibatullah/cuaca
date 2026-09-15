import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../entities/daily_forecast.dart';
import '../repositories/weather_repository.dart';

class GetWeeklyForecast {
  final WeatherRepository repository;

  const GetWeeklyForecast(this.repository);

  Future<Either<Failure, List<DailyForecast>>> call({
    required double lat,
    required double lon,
  }) {
    return repository.getWeeklyForecast(lat: lat, lon: lon);
  }
}

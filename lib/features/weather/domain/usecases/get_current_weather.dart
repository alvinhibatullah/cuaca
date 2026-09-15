import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../entities/current_weather.dart';
import '../repositories/weather_repository.dart';

class GetCurrentWeather {
  final WeatherRepository repository;

  const GetCurrentWeather(this.repository);

  Future<Either<Failure, CurrentWeather>> call({
    required double lat,
    required double lon,
    required String locationId,
    required String locationName,
  }) {
    return repository.getCurrentWeather(
      lat: lat,
      lon: lon,
      locationId: locationId,
      locationName: locationName,
    );
  }
}

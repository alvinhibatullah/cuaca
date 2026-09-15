import '../../domain/entities/current_weather.dart';

class CurrentWeatherModel extends CurrentWeather {
  const CurrentWeatherModel({
    required super.locationId,
    required super.locationName,
    required super.temp,
    required super.feelsLike,
    required super.humidity,
    required super.windSpeed,
    required super.pressure,
    required super.uvIndex,
    required super.conditionMain,
    required super.conditionDescription,
    required super.iconCode,
    required super.sunrise,
    required super.sunset,
    required super.updatedAt,
  });

  factory CurrentWeatherModel.fromJson(
    Map<String, dynamic> json, {
    required String locationId,
    required String locationName,
  }) {
    // Support both standard weather API response and OneCall API response
    final current = json.containsKey('current') ? json['current'] : json;
    final weatherList = current['weather'] as List<dynamic>? ?? [];
    final weatherObj = weatherList.isNotEmpty ? weatherList.first : {};

    final mainObj = json.containsKey('main') ? json['main'] : current;
    final windObj = json.containsKey('wind') ? json['wind'] : current;
    final sysObj = json.containsKey('sys') ? json['sys'] : current;

    return CurrentWeatherModel(
      locationId: locationId,
      locationName: locationName,
      temp: ((mainObj['temp'] ?? current['temp'] ?? 0.0) as num).toDouble(),
      feelsLike: ((mainObj['feels_like'] ?? current['feels_like'] ?? 0.0) as num).toDouble(),
      humidity: ((mainObj['humidity'] ?? current['humidity'] ?? 0) as num).toInt(),
      windSpeed: ((windObj['speed'] ?? current['wind_speed'] ?? 0.0) as num).toDouble(),
      pressure: ((mainObj['pressure'] ?? current['pressure'] ?? 1013) as num).toInt(),
      uvIndex: ((current['uvi'] ?? 0.0) as num).toDouble(),
      conditionMain: weatherObj['main'] ?? 'Clear',
      conditionDescription: weatherObj['description'] ?? 'Cerah',
      iconCode: weatherObj['icon'] ?? '01d',
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        (((sysObj['sunrise'] ?? current['sunrise'] ?? 0) as num).toInt()) * 1000,
      ),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        (((sysObj['sunset'] ?? current['sunset'] ?? 0) as num).toInt()) * 1000,
      ),
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'locationId': locationId,
      'locationName': locationName,
      'temp': temp,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'pressure': pressure,
      'uvIndex': uvIndex,
      'conditionMain': conditionMain,
      'conditionDescription': conditionDescription,
      'iconCode': iconCode,
      'sunrise': sunrise.millisecondsSinceEpoch,
      'sunset': sunset.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory CurrentWeatherModel.fromCacheJson(Map<String, dynamic> json) {
    return CurrentWeatherModel(
      locationId: json['locationId'] ?? '',
      locationName: json['locationName'] ?? '',
      temp: (json['temp'] as num).toDouble(),
      feelsLike: (json['feelsLike'] as num).toDouble(),
      humidity: (json['humidity'] as num).toInt(),
      windSpeed: (json['windSpeed'] as num).toDouble(),
      pressure: (json['pressure'] as num).toInt(),
      uvIndex: (json['uvIndex'] as num).toDouble(),
      conditionMain: json['conditionMain'] ?? 'Clear',
      conditionDescription: json['conditionDescription'] ?? '',
      iconCode: json['iconCode'] ?? '01d',
      sunrise: DateTime.fromMillisecondsSinceEpoch(json['sunrise'] ?? 0),
      sunset: DateTime.fromMillisecondsSinceEpoch(json['sunset'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] ?? 0),
    );
  }
}

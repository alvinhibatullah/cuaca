import '../../domain/entities/hourly_forecast.dart';

class HourlyForecastModel extends HourlyForecast {
  const HourlyForecastModel({
    required super.time,
    required super.temp,
    required super.conditionMain,
    required super.iconCode,
    required super.pop,
  });

  factory HourlyForecastModel.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weatherObj = weatherList.isNotEmpty ? weatherList.first : {};
    final mainObj = json.containsKey('main') ? json['main'] : json;

    return HourlyForecastModel(
      time: DateTime.fromMillisecondsSinceEpoch(
        ((json['dt'] as num).toInt()) * 1000,
      ),
      temp: ((mainObj['temp'] ?? json['temp'] ?? 0.0) as num).toDouble(),
      conditionMain: weatherObj['main'] ?? 'Clear',
      iconCode: weatherObj['icon'] ?? '01d',
      pop: ((json['pop'] ?? 0.0) as num).toDouble(),
    );
  }
}

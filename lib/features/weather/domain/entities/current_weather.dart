class CurrentWeather {
  final String locationId;
  final String locationName;
  final double temp;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final double uvIndex;
  final String conditionMain;
  final String conditionDescription;
  final String iconCode;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime updatedAt;

  const CurrentWeather({
    required this.locationId,
    required this.locationName,
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.uvIndex,
    required this.conditionMain,
    required this.conditionDescription,
    required this.iconCode,
    required this.sunrise,
    required this.sunset,
    required this.updatedAt,
  });
}

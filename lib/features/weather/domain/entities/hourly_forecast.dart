class HourlyForecast {
  final DateTime time;
  final double temp;
  final String conditionMain;
  final String iconCode;
  final double pop; // Probability of precipitation (0.0 to 1.0)

  const HourlyForecast({
    required this.time,
    required this.temp,
    required this.conditionMain,
    required this.iconCode,
    required this.pop,
  });
}

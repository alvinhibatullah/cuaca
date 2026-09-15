class DailyForecast {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String conditionMain;
  final String conditionDescription;
  final String iconCode;
  final double pop; // Probability of precipitation

  const DailyForecast({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.conditionMain,
    required this.conditionDescription,
    required this.iconCode,
    required this.pop,
  });
}

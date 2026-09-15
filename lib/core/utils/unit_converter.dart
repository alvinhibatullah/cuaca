class UnitConverter {
  static double celsiusToFahrenheit(double celsius) {
    return (celsius * 9 / 5) + 32;
  }

  static double fahrenheitToCelsius(double fahrenheit) {
    return (fahrenheit - 32) * 5 / 9;
  }

  static double msToKmh(double ms) {
    return ms * 3.6;
  }

  static String formatTemperature(double tempInCelsius, {bool isImperial = false}) {
    if (isImperial) {
      final f = celsiusToFahrenheit(tempInCelsius);
      return '${f.round()}°F';
    }
    return '${tempInCelsius.round()}°C';
  }

  static String formatWindSpeed(double ms, {bool isImperial = false}) {
    if (isImperial) {
      final mph = ms * 2.23694;
      return '${mph.toStringAsFixed(1)} mph';
    }
    final kmh = msToKmh(ms);
    return '${kmh.toStringAsFixed(1)} km/h';
  }
}

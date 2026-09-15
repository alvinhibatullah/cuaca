class ApiConstants {
  static const String baseUrl = 'https://api.openweathermap.org';
  static const String defaultApiKey = '8d1234567890abcdef1234567890abcd'; // Replace with real key in .env
  
  // Endpoints
  static const String geocodingDirect = '/geo/1.0/direct';
  static const String geocodingReverse = '/geo/1.0/reverse';
  static const String oneCall = '/data/3.0/onecall';
  static const String currentWeather = '/data/2.5/weather';
  static const String forecast5Day = '/data/2.5/forecast';
  static const String mapTile = '/map/2.0/weather';
}

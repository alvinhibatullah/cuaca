class AppConstants {
  static const String appName = 'Weather App';
  static const String hiveBoxLocations = 'saved_locations_box';
  static const String hiveBoxWeatherCache = 'weather_cache_box';
  static const String prefsUnitKey = 'selected_unit'; // metric vs imperial
  static const String prefsThemeKey = 'selected_theme'; // light, dark, system
  static const String prefsNotifKey = 'notifications_enabled';
  
  static const Duration cacheValidityDuration = Duration(minutes: 20);
}

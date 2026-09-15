import 'package:home_widget/home_widget.dart';
import '../../../weather/domain/entities/current_weather.dart';

class HomeWidgetDataSource {
  Future<void> updateWidgetData(CurrentWeather weather) async {
    try {
      await HomeWidget.saveWidgetData<String>('location_name', weather.locationName);
      await HomeWidget.saveWidgetData<String>('temp_str', '${weather.temp.round()}°');
      await HomeWidget.saveWidgetData<String>('condition_text', weather.conditionDescription);
      await HomeWidget.saveWidgetData<String>('icon_code', weather.iconCode);
      await HomeWidget.updateWidget(
        name: 'WeatherHomeScreenWidgetProvider',
        androidName: 'WeatherHomeScreenWidgetProvider',
      );
    } catch (e) {
      // Ignored if platform does not support widget or plugin not bound
    }
  }
}

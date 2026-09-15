import '../../../weather/domain/entities/current_weather.dart';
import '../../data/datasources/home_widget_datasource.dart';

class UpdateHomeWidget {
  final HomeWidgetDataSource dataSource;
  UpdateHomeWidget(this.dataSource);

  Future<void> call(CurrentWeather weather) {
    return dataSource.updateWidgetData(weather);
  }
}

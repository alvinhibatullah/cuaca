import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/map_layer_type.dart';

class WeatherTileProvider {
  static String getTileUrlTemplate(MapLayerType layerType) {
    final apiKey = dotenv.env['OWM_API_KEY'] ?? ApiConstants.defaultApiKey;
    return '${ApiConstants.baseUrl}/map/2.0/weather/${layerType.code}/{z}/{x}/{y}.png?appid=$apiKey';
  }
}

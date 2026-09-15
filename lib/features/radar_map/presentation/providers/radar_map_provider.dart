import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/map_layer_type.dart';

class RadarMapNotifier extends StateNotifier<MapLayerType> {
  RadarMapNotifier() : super(MapLayerType.precipitation);

  void selectLayer(MapLayerType layer) {
    state = layer;
  }
}

final selectedMapLayerProvider =
    StateNotifierProvider<RadarMapNotifier, MapLayerType>((ref) {
  return RadarMapNotifier();
});

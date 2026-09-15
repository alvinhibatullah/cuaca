import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../data/datasources/weather_tile_provider.dart';
import '../../domain/entities/map_layer_type.dart';
import '../providers/radar_map_provider.dart';

class RadarMapScreen extends ConsumerWidget {
  const RadarMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLayer = ref.watch(selectedMapLayerProvider);
    final tileUrl = WeatherTileProvider.getTileUrlTemplate(selectedLayer);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Radar Cuaca'),
      ),
      body: Stack(
        children: [
          // FlutterMap
          FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(-6.2088, 106.8456), // Default Jakarta
              initialZoom: 6.5,
              minZoom: 3.0,
              maxZoom: 12.0,
            ),
            children: [
              // OpenStreetMap Base Tile Layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.cuaca',
              ),

              // OpenWeatherMap Overlay Tile Layer.
              // flutter_map 7 menghapus parameter `opacity` dari TileLayer,
              // jadi transparansinya dibungkus dari luar.
              Opacity(
                opacity: 0.65,
                child: TileLayer(
                  urlTemplate: tileUrl,
                  userAgentPackageName: 'com.example.cuaca',
                ),
              ),
            ],
          ),

          // Layer Toggle Selector Bar
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: MapLayerType.values.map((layer) {
                    final isSelected = layer == selectedLayer;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(
                          layer.label,
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: Colors.amberAccent,
                        backgroundColor: Colors.white24,
                        onSelected: (_) {
                          ref.read(selectedMapLayerProvider.notifier).selectLayer(layer);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

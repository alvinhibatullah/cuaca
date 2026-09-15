import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';

import '../providers/saved_locations_provider.dart';

class ManageLocationsScreen extends ConsumerWidget {
  const ManageLocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(savedLocationsProvider);
    final theme = SkyAtmosphere.clearNight();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Lokasi')),
      body: locationsAsync.when(
        data: (locations) {
          if (locations.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada lokasi tersimpan.\n'
                  'Lokasimu terdeteksi otomatis lewat GPS saat app dibuka.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            );
          }

          return ReorderableListView.builder(
            itemCount: locations.length,
            onReorder: (oldIndex, newIndex) {
              if (newIndex > oldIndex) newIndex--;
              final item = locations.removeAt(oldIndex);
              locations.insert(newIndex, item);
              final reordered = locations
                  .asMap()
                  .entries
                  .map((e) => e.value.copyWith(order: e.key))
                  .toList();

              final localDs = ref.read(locationLocalDataSourceProvider);
              localDs.saveAllLocations(reordered);
              ref.read(savedLocationsProvider.notifier).loadSavedLocations();
            },
            itemBuilder: (context, index) {
              final loc = locations[index];
              return Dismissible(
                key: ValueKey(loc.id),
                background: Container(
                  color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete_rounded, color: Colors.white),
                ),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  ref.read(savedLocationsProvider.notifier).removeLocation(loc.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${loc.name} dihapus dari favorit')),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: Icon(
                      loc.isPrimary ? Icons.star_rounded : Icons.location_city_rounded,
                      color: loc.isPrimary ? Colors.amber : theme.accentColor,
                    ),
                    title: Text(
                      loc.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Text(
                      'Lat: ${loc.lat.toStringAsFixed(2)}, Lon: ${loc.lon.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 12, color: Colors.white60),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                          onPressed: () {
                            ref.read(savedLocationsProvider.notifier).removeLocation(loc.id);
                          },
                        ),
                        const Icon(Icons.drag_handle_rounded, color: Colors.white38),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

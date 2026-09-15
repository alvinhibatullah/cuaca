import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../location/presentation/providers/saved_locations_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/living_sky_header.dart';
import '../widgets/weather_metrics_grid.dart';
import '../widgets/weekly_forecast_list.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(savedLocationsProvider);
    final settingsState = ref.watch(settingsProvider);

    return Scaffold(
      body: locationsAsync.when(
        data: (locations) {
          if (locations.isEmpty) {
            return _buildEmptyState(
              onDetect: () => ref.read(savedLocationsProvider.notifier).initialize(),
            );
          }

          return Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: locations.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final loc = locations[index];
                  final params = LocationParams(
                    lat: loc.lat,
                    lon: loc.lon,
                    locationId: loc.id,
                    locationName: loc.name,
                  );

                  return _WeatherLocationPage(
                    params: params,
                    isImperial: settingsState.isImperial,
                  );
                },
              ),

              // Top Page Indicator & Action Bar
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Location Page Dots
                      Row(
                        children: List.generate(locations.length, (idx) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 8,
                            width: _currentPage == idx ? 20 : 8,
                            decoration: BoxDecoration(
                              color: _currentPage == idx ? Colors.white : Colors.white38,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                      // Penambahan kota manual sudah dihapus; tombol ini
                      // sekarang mendeteksi ulang posisi lewat GPS.
                      IconButton(
                        onPressed: () =>
                            ref.read(savedLocationsProvider.notifier).initialize(),
                        icon: const Icon(Icons.my_location_rounded, color: Colors.white),
                        tooltip: 'Perbarui lokasi saat ini',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingView(message: 'Memuat lokasi tersimpan...'),
        error: (err, _) => ErrorView(
          failure: err is Failure ? err : ServerFailure(err.toString()),
          onRetry: () => ref.read(savedLocationsProvider.notifier).loadSavedLocations(),
        ),
      ),
    );
  }

  Widget _buildEmptyState({required VoidCallback onDetect}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: SkyAtmosphere.clearDay().gradientColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.my_location_rounded, size: 64, color: Colors.white70),
              const SizedBox(height: 16),
              const Text(
                'Izinkan akses lokasi',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'Supaya cuaca yang ditampilkan sesuai daerahmu.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.white70),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onDetect,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.my_location_rounded),
                label: const Text('Izinkan lokasi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherLocationPage extends ConsumerWidget {
  final LocationParams params;
  final bool isImperial;

  const _WeatherLocationPage({
    required this.params,
    required this.isImperial,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(currentWeatherProvider(params));
    final hourlyAsync = ref.watch(hourlyForecastProvider(params));
    final weeklyAsync = ref.watch(weeklyForecastProvider(params));

    return weatherAsync.when(
      data: (weather) {
        final atmosphere = SkyAtmosphere.fromWeather(
          weatherCondition: weather.conditionMain,
          isDaytime: weather.iconCode.endsWith('d'),
          time: DateTime.now(),
        );

        return LivingSkyHeader(
          atmosphere: atmosphere,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(currentWeatherProvider(params));
              ref.invalidate(hourlyForecastProvider(params));
              ref.invalidate(weeklyForecastProvider(params));
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      CurrentWeatherCard(
                        weather: weather,
                        atmosphere: atmosphere,
                        isImperial: isImperial,
                      ),
                      const SizedBox(height: 20),

                      // Offline cache banner check
                      if (DateTime.now().difference(weather.updatedAt).inMinutes > 20)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.offline_bolt_rounded, size: 14, color: Colors.amberAccent),
                              const SizedBox(width: 6),
                              Text(
                                'Menampilkan data cache (${DateFormatter.formatTime(weather.updatedAt)})',
                                style: const TextStyle(fontSize: 12, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),

                      // Hourly Forecast
                      hourlyAsync.when(
                        data: (hourly) => HourlyForecastList(
                          hourlyList: hourly,
                          atmosphere: atmosphere,
                          isImperial: isImperial,
                        ),
                        loading: () => const SizedBox(height: 100),
                        error: (_, __) => const SizedBox.shrink(),
                      ),

                      // Weekly 7-Day Forecast
                      weeklyAsync.when(
                        data: (weekly) => WeeklyForecastList(
                          weeklyList: weekly,
                          atmosphere: atmosphere,
                          isImperial: isImperial,
                        ),
                        loading: () => const SizedBox(height: 150),
                        error: (_, __) => const SizedBox.shrink(),
                      ),

                      // Meteorology Metrics Grid
                      WeatherMetricsGrid(
                        weather: weather,
                        atmosphere: atmosphere,
                        isImperial: isImperial,
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: SkyAtmosphere.clearNight().gradientColors),
        ),
        child: const LoadingView(message: 'Memuat data cuaca...'),
      ),
      error: (err, _) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: SkyAtmosphere.storm().gradientColors),
        ),
        child: ErrorView(
          failure: err is Failure ? err : ServerFailure(err.toString()),
          onRetry: () {
            ref.invalidate(currentWeatherProvider(params));
          },
        ),
      ),
    );
  }
}

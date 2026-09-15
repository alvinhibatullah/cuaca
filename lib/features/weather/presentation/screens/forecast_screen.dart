import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/frosted_glass_card.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../location/presentation/providers/saved_locations_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/entities/hourly_forecast.dart';
import '../providers/weather_provider.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/weekly_forecast_list.dart';

/// Layar prakiraan: menjawab "bakal hujan atau tidak, dan kapan".
///
/// Menggantikan tab "Kelola Lokasi" yang lama, yang menambah kota lewat ketik
/// bebas lalu mengambil tebakan pertama geocoder tanpa konfirmasi maupun peta —
/// sehingga koordinat yang tersimpan sering bukan kota yang dimaksud.
class ForecastScreen extends ConsumerWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(savedLocationsProvider);
    final isImperial = ref.watch(settingsProvider).isImperial;

    return Scaffold(
      appBar: AppBar(title: const Text('Prakiraan')),
      body: locationsAsync.when(
        loading: () => const LoadingView(message: 'Mencari lokasimu...'),
        error: (err, _) => ErrorView(
          failure: err is Failure ? err : ServerFailure(err.toString()),
          onRetry: () => ref.read(savedLocationsProvider.notifier).initialize(),
        ),
        data: (locations) {
          if (locations.isEmpty) {
            return const Center(child: Text('Belum ada lokasi.'));
          }

          final primary = locations.first;
          final params = LocationParams(
            lat: primary.lat,
            lon: primary.lon,
            locationId: primary.id,
            locationName: primary.name,
          );

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(hourlyForecastProvider(params));
              ref.invalidate(weeklyForecastProvider(params));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _LocationBanner(
                  name: primary.name,
                  gpsFailure: ref.read(savedLocationsProvider.notifier).gpsFailure,
                  onRetry: () => ref.read(savedLocationsProvider.notifier).initialize(),
                ),
                _ForecastBody(params: params, isImperial: isImperial),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LocationBanner extends StatelessWidget {
  final String name;
  final Failure? gpsFailure;
  final VoidCallback onRetry;

  const _LocationBanner({
    required this.name,
    required this.gpsFailure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                gpsFailure == null ? Icons.my_location_rounded : Icons.location_off_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          // Izin lokasi ditolak bukan kondisi error — app tetap berguna dengan
          // lokasi terakhir. Jadi ditampilkan sebagai ajakan, bukan layar error.
          if (gpsFailure != null) ...[
            const SizedBox(height: 8),
            Text(
              gpsFailure!.message,
              style: theme.textTheme.bodySmall,
            ),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba deteksi lokasi lagi'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ForecastBody extends ConsumerWidget {
  final LocationParams params;
  final bool isImperial;

  const _ForecastBody({required this.params, required this.isImperial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hourlyAsync = ref.watch(hourlyForecastProvider(params));
    final weeklyAsync = ref.watch(weeklyForecastProvider(params));

    // Atmosfer diambil dari kondisi terdekat supaya kartu di layar ini senada
    // dengan langit di layar Cuaca.
    final atmosphere = SkyAtmosphere.fromWeather(
      weatherCondition: hourlyAsync.valueOrNull?.firstOrNull?.conditionMain ?? 'Clear',
      isDaytime: hourlyAsync.valueOrNull?.firstOrNull?.iconCode.endsWith('d') ?? true,
      time: DateTime.now(),
    );

    return Column(
      children: [
        hourlyAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: LoadingView(message: 'Memuat prakiraan...'),
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: ErrorView(
              failure: err is Failure ? err : ServerFailure(err.toString()),
              onRetry: () => ref.invalidate(hourlyForecastProvider(params)),
            ),
          ),
          data: (hourly) => Column(
            children: [
              _RainOutlookCard(hourly: hourly, atmosphere: atmosphere),
              HourlyForecastList(
                hourlyList: hourly,
                atmosphere: atmosphere,
                isImperial: isImperial,
              ),
            ],
          ),
        ),
        weeklyAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (weekly) => WeeklyForecastList(
            weeklyList: weekly,
            atmosphere: atmosphere,
            isImperial: isImperial,
          ),
        ),
      ],
    );
  }
}

/// Ringkasan sekali-lihat: kapan hujan berikutnya, atau kabar bahwa tidak ada.
class _RainOutlookCard extends StatelessWidget {
  final List<HourlyForecast> hourly;
  final SkyAtmosphere atmosphere;

  const _RainOutlookCard({required this.hourly, required this.atmosphere});

  @override
  Widget build(BuildContext context) {
    if (hourly.isEmpty) return const SizedBox.shrink();

    final outlook = _findNextRain(hourly);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: FrostedGlassCard(
        backgroundColor: atmosphere.cardBackground,
        borderColor: atmosphere.cardBorder,
        borderRadius: 20,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(outlook.icon, size: 32, color: atmosphere.accentColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    outlook.headline,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: atmosphere.textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    outlook.detail,
                    style: TextStyle(
                      fontSize: 13,
                      color: atmosphere.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _RainOutlook _findNextRain(List<HourlyForecast> list) {
    for (final slot in list) {
      final isWet = slot.conditionMain.toLowerCase().contains('rain') ||
          slot.conditionMain.toLowerCase().contains('thunder') ||
          slot.conditionMain.toLowerCase().contains('drizzle');
      // Ambang 40%: di bawah itu peluangnya terlalu kecil untuk diumumkan
      // sebagai "akan hujan" dan malah bikin ramalannya terasa cerewet.
      if (isWet || slot.pop >= 0.4) {
        final jam = slot.time.hour.toString().padLeft(2, '0');
        final menit = slot.time.minute.toString().padLeft(2, '0');
        return _RainOutlook(
          icon: Icons.umbrella_rounded,
          headline: '${_capitalize(slot.conditionMain)} sekitar pukul $jam.$menit',
          detail: 'Peluang hujan ${(slot.pop * 100).round()}%. Siapkan payung.',
        );
      }
    }

    return const _RainOutlook(
      icon: Icons.wb_sunny_rounded,
      headline: 'Tidak ada hujan diperkirakan',
      detail: 'Sepanjang jangkauan prakiraan berikut, langit relatif aman.',
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';
}

class _RainOutlook {
  final IconData icon;
  final String headline;
  final String detail;

  const _RainOutlook({
    required this.icon,
    required this.headline,
    required this.detail,
  });
}

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/frosted_glass_card.dart';
import '../../domain/entities/hourly_forecast.dart';

class HourlyForecastList extends StatelessWidget {
  final List<HourlyForecast> hourlyList;
  final SkyAtmosphere atmosphere;
  final bool isImperial;

  const HourlyForecastList({
    super.key,
    required this.hourlyList,
    required this.atmosphere,
    required this.isImperial,
  });

  @override
  Widget build(BuildContext context) {
    if (hourlyList.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: FrostedGlassCard(
        backgroundColor: atmosphere.cardBackground,
        borderColor: atmosphere.cardBorder,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
        child: SizedBox(
          // +18 dari 110: memberi ruang untuk baris penanda tanggal di atas jam.
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hourlyList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = hourlyList[index];
              final timeStr = DateFormatter.formatTime(item.time);
              final tempStr = UnitConverter.formatTemperature(item.temp, isImperial: isImperial);

              // Tanpa endpoint berbayar, satu strip bisa mencakup 72 jam —
              // "01.00" jadi ambigu. Tanggal ditampilkan hanya saat harinya
              // berganti, supaya tidak berulang di setiap kolom.
              final previous = index == 0 ? null : hourlyList[index - 1].time;
              final gantiHari = previous == null || previous.day != item.time.day;
              final dayLabel = !gantiHari
                  ? ''
                  : (index == 0
                      ? DateFormatter.formatRelativeDayName(item.time)
                      : DateFormatter.formatShortDate(item.time));

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 14,
                    child: Text(
                      dayLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: atmosphere.accentColor,
                      ),
                    ),
                  ),
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      color: atmosphere.secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Icon(
                    _getWeatherIcon(item.conditionMain),
                    size: 26,
                    color: atmosphere.accentColor,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tempStr,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: atmosphere.textColor,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('rain')) return Icons.water_drop_rounded;
    if (c.contains('cloud')) return Icons.cloud_rounded;
    if (c.contains('thunder')) return Icons.flash_on_rounded;
    if (c.contains('snow')) return Icons.ac_unit_rounded;
    return Icons.wb_sunny_rounded;
  }
}

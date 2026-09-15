import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/frosted_glass_card.dart';
import '../../domain/entities/daily_forecast.dart';

class WeeklyForecastList extends StatelessWidget {
  final List<DailyForecast> weeklyList;
  final SkyAtmosphere atmosphere;
  final bool isImperial;

  const WeeklyForecastList({
    super.key,
    required this.weeklyList,
    required this.atmosphere,
    required this.isImperial,
  });

  @override
  Widget build(BuildContext context) {
    if (weeklyList.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: FrostedGlassCard(
        backgroundColor: atmosphere.cardBackground,
        borderColor: atmosphere.cardBorder,
        borderRadius: 20,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 18, color: atmosphere.accentColor),
                const SizedBox(width: 8),
                Text(
                  // Jumlahnya mengikuti data yang benar-benar diterima: One
                  // Call 3.0 memberi 7 hari, endpoint gratis 5-6.
                  'PRAKIRAAN ${weeklyList.length} HARI',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: atmosphere.accentColor,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: weeklyList.length,
              separatorBuilder: (_, __) => Divider(
                color: atmosphere.cardBorder.withValues(alpha: 0.4),
                height: 16,
              ),
              itemBuilder: (context, index) {
                final item = weeklyList[index];
                final dayStr = DateFormatter.formatRelativeDayName(item.date);
                final dateStr = DateFormatter.formatShortDate(item.date);
                final minTempStr = UnitConverter.formatTemperature(item.tempMin, isImperial: isImperial);
                final maxTempStr = UnitConverter.formatTemperature(item.tempMax, isImperial: isImperial);

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Hari + tanggal, supaya "Rab" tidak perlu ditebak
                    // jatuh pada tanggal berapa.
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dayStr,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: atmosphere.textColor,
                            ),
                          ),
                          Text(
                            dateStr,
                            style: TextStyle(
                              fontSize: 12,
                              color: atmosphere.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Kondisi sebagai teks, bukan cuma ikon — "berawan" dan
                    // "hujan ringan" sulit dibedakan dari bentuk ikon saja.
                    Expanded(
                      flex: 5,
                      child: Row(
                        children: [
                          Icon(
                            _getWeatherIcon(item.conditionMain),
                            size: 22,
                            color: atmosphere.accentColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _capitalize(item.conditionDescription),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: atmosphere.textColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (item.pop > 0.2)
                                  Text(
                                    'Hujan ${(item.pop * 100).round()}%',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.blueAccent.shade100,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            minTempStr,
                            style: TextStyle(
                              fontSize: 14,
                              color: atmosphere.secondaryTextColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            maxTempStr,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: atmosphere.textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  IconData _getWeatherIcon(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('rain')) return Icons.water_drop_rounded;
    if (c.contains('cloud')) return Icons.cloud_rounded;
    if (c.contains('thunder')) return Icons.flash_on_rounded;
    if (c.contains('snow')) return Icons.ac_unit_rounded;
    return Icons.wb_sunny_rounded;
  }
}

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/frosted_glass_card.dart';
import '../../domain/entities/current_weather.dart';

class WeatherMetricsGrid extends StatelessWidget {
  final CurrentWeather weather;
  final SkyAtmosphere atmosphere;
  final bool isImperial;

  const WeatherMetricsGrid({
    super.key,
    required this.weather,
    required this.atmosphere,
    required this.isImperial,
  });

  @override
  Widget build(BuildContext context) {
    final windSpeedStr = UnitConverter.formatWindSpeed(weather.windSpeed, isImperial: isImperial);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, size: 18, color: atmosphere.accentColor),
                const SizedBox(width: 8),
                Text(
                  'INSTRUMEN METEOROLOGI',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: atmosphere.accentColor,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildMetricCard(
                icon: Icons.air_rounded,
                label: 'ANGIN',
                value: windSpeedStr,
              ),
              _buildMetricCard(
                icon: Icons.water_drop_outlined,
                label: 'KELEMBAPAN',
                value: '${weather.humidity}%',
              ),
              _buildMetricCard(
                icon: Icons.speed_rounded,
                label: 'TEKANAN',
                value: '${weather.pressure} hPa',
              ),
              _buildMetricCard(
                icon: Icons.wb_sunny_outlined,
                label: 'UV INDEX',
                value: weather.uvIndex.toStringAsFixed(1),
              ),
              _buildMetricCard(
                icon: Icons.wb_twilight_rounded,
                label: 'TERBIT',
                value: DateFormatter.formatTime(weather.sunrise),
              ),
              _buildMetricCard(
                icon: Icons.brightness_3_rounded,
                label: 'TERBENAM',
                value: DateFormatter.formatTime(weather.sunset),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return FrostedGlassCard(
      backgroundColor: atmosphere.cardBackground,
      borderColor: atmosphere.cardBorder,
      borderRadius: 14,
      padding: const EdgeInsets.all(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: atmosphere.secondaryTextColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: atmosphere.secondaryTextColor,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: atmosphere.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

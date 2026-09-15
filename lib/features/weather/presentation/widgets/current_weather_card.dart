import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../domain/entities/current_weather.dart';

class CurrentWeatherCard extends StatelessWidget {
  final CurrentWeather weather;
  final SkyAtmosphere atmosphere;
  final bool isImperial;

  const CurrentWeatherCard({
    super.key,
    required this.weather,
    required this.atmosphere,
    required this.isImperial,
  });

  @override
  Widget build(BuildContext context) {
    final tempStr = UnitConverter.formatTemperature(weather.temp, isImperial: isImperial);
    final feelsLikeStr = UnitConverter.formatTemperature(weather.feelsLike, isImperial: isImperial);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        // Location Name
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_on_rounded, size: 20, color: atmosphere.accentColor),
            const SizedBox(width: 6),
            Text(
              weather.locationName,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: atmosphere.textColor,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Big Display Temperature (Space Grotesk style)
        Text(
          tempStr,
          style: TextStyle(
            fontSize: 76,
            fontWeight: FontWeight.w500,
            color: atmosphere.textColor,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 8),

        // Weather Condition Description
        Text(
          weather.conditionDescription.toUpperCase(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: atmosphere.accentColor,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),

        // Feels Like
        Text(
          'Terasa seperti $feelsLikeStr',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: atmosphere.secondaryTextColor,
          ),
        ),
      ],
    );
  }
}

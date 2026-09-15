import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AtmosphereState {
  dawnHaze,
  clearDay,
  overcastDay,
  duskEmber,
  clearNight,
  storm,
}

class SkyAtmosphere {
  final AtmosphereState state;
  final List<Color> gradientColors;
  final Color accentColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color cardBackground;
  final Color cardBorder;

  const SkyAtmosphere({
    required this.state,
    required this.gradientColors,
    required this.accentColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.cardBackground,
    required this.cardBorder,
  });

  factory SkyAtmosphere.fromWeather({
    required String weatherCondition,
    required bool isDaytime,
    required DateTime time,
  }) {
    final condition = weatherCondition.toLowerCase();
    final hour = time.hour;

    // Check storm / heavy rain first
    if (condition.contains('thunderstorm') ||
        condition.contains('extreme') ||
        condition.contains('heavy rain') ||
        condition.contains('squall') ||
        condition.contains('tornado')) {
      return SkyAtmosphere.storm();
    }

    // Check dawn (5am - 7am)
    if (hour >= 5 && hour < 7) {
      return SkyAtmosphere.dawnHaze();
    }

    // Check dusk (17pm - 19pm / 5pm - 7pm)
    if (hour >= 17 && hour < 19) {
      return SkyAtmosphere.duskEmber();
    }

    // Night time
    if (!isDaytime || hour >= 19 || hour < 5) {
      return SkyAtmosphere.clearNight();
    }

    // Overcast day
    if (condition.contains('cloud') ||
        condition.contains('overcast') ||
        condition.contains('rain') ||
        condition.contains('drizzle') ||
        condition.contains('mist') ||
        condition.contains('fog') ||
        condition.contains('haze')) {
      return SkyAtmosphere.overcastDay();
    }

    // Clear day
    return SkyAtmosphere.clearDay();
  }

  factory SkyAtmosphere.dawnHaze() {
    return const SkyAtmosphere(
      state: AtmosphereState.dawnHaze,
      gradientColors: [Color(0xFFFFB89C), Color(0xFFFF8B6B)],
      accentColor: Color(0xFFFFD874),
      textColor: Color(0xFF1B2430),
      secondaryTextColor: Color(0xFF4A5568),
      cardBackground: Color(0x2E000000),
      cardBorder: Color(0x33000000),
    );
  }

  factory SkyAtmosphere.clearDay() {
    return const SkyAtmosphere(
      state: AtmosphereState.clearDay,
      gradientColors: [Color(0xFF4FA8E0), Color(0xFF1E6FBF)],
      accentColor: Color(0xFFFFE066),
      textColor: Color(0xFFF7F9FC),
      secondaryTextColor: Color(0xD9F7F9FC),
      cardBackground: Color(0x24FFFFFF),
      cardBorder: Color(0x33FFFFFF),
    );
  }

  factory SkyAtmosphere.overcastDay() {
    return const SkyAtmosphere(
      state: AtmosphereState.overcastDay,
      gradientColors: [Color(0xFF8B96A5), Color(0xFF5C6B7A)],
      accentColor: Color(0xFFC9D3DC),
      textColor: Color(0xFFF7F9FC),
      secondaryTextColor: Color(0xD9F7F9FC),
      cardBackground: Color(0x24FFFFFF),
      cardBorder: Color(0x33FFFFFF),
    );
  }

  factory SkyAtmosphere.duskEmber() {
    return const SkyAtmosphere(
      state: AtmosphereState.duskEmber,
      gradientColors: [Color(0xFF6A4C93), Color(0xFFB5548A)],
      accentColor: Color(0xFFFF9F6B),
      textColor: Color(0xFFF7F9FC),
      secondaryTextColor: Color(0xD9F7F9FC),
      cardBackground: Color(0x24FFFFFF),
      cardBorder: Color(0x33FFFFFF),
    );
  }

  factory SkyAtmosphere.clearNight() {
    return const SkyAtmosphere(
      state: AtmosphereState.clearNight,
      gradientColors: [Color(0xFF0B1A3A), Color(0xFF1F3A66)],
      accentColor: Color(0xFFC9D6F5),
      textColor: Color(0xFFF7F9FC),
      secondaryTextColor: Color(0xBFCAE0FF),
      cardBackground: Color(0x1FFFFFFF),
      cardBorder: Color(0x2BFFFFFF),
    );
  }

  factory SkyAtmosphere.storm() {
    return const SkyAtmosphere(
      state: AtmosphereState.storm,
      gradientColors: [Color(0xFF2E2A4A), Color(0xFF46374F)],
      accentColor: Color(0xFF9C8CFF),
      textColor: Color(0xFFF7F9FC),
      secondaryTextColor: Color(0xD9F7F9FC),
      cardBackground: Color(0x24FFFFFF),
      cardBorder: Color(0x33FFFFFF),
    );
  }
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B1A3A),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 64,
          fontWeight: FontWeight.w500,
          color: Colors.white,
          height: 1.1,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: Colors.white70,
        ),
        bodySmall: GoogleFonts.ibmPlexMono(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: Colors.white60,
        ),
      ),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF4FA8E0),
        secondary: Color(0xFFFFD874),
        surface: Color(0xFF1F3A66),
      ),
    );
  }
}

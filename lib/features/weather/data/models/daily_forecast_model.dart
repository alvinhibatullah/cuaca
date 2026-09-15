import '../../domain/entities/daily_forecast.dart';

class DailyForecastModel extends DailyForecast {
  const DailyForecastModel({
    required super.date,
    required super.tempMin,
    required super.tempMax,
    required super.conditionMain,
    required super.conditionDescription,
    required super.iconCode,
    required super.pop,
  });

  factory DailyForecastModel.fromJson(Map<String, dynamic> json) {
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weatherObj = weatherList.isNotEmpty ? weatherList.first : {};
    final tempObj = json['temp'] as Map<String, dynamic>? ?? {};

    return DailyForecastModel(
      date: DateTime.fromMillisecondsSinceEpoch(
        ((json['dt'] as num).toInt()) * 1000,
      ),
      tempMin: ((tempObj['min'] ?? json['temp_min'] ?? 0.0) as num).toDouble(),
      tempMax: ((tempObj['max'] ?? json['temp_max'] ?? 0.0) as num).toDouble(),
      conditionMain: weatherObj['main'] ?? 'Clear',
      conditionDescription: weatherObj['description'] ?? 'Cerah',
      iconCode: weatherObj['icon'] ?? '01d',
      pop: ((json['pop'] ?? 0.0) as num).toDouble(),
    );
  }

  /// Meringkas `list` dari `/data/2.5/forecast` (5 hari, tiap 3 jam) menjadi
  /// satu baris per hari.
  ///
  /// Dipakai saat One Call 3.0 tidak tersedia — endpoint klasik gratis tidak
  /// punya blok `daily`, jadi ringkasannya dihitung di sisi aplikasi
  /// (alternatif yang disebut README §6.2).
  static List<DailyForecastModel> aggregateFrom3Hourly(List<dynamic> entries) {
    final byDay = <String, List<Map<String, dynamic>>>{};

    for (final raw in entries) {
      if (raw is! Map) continue;
      final entry = Map<String, dynamic>.from(raw);
      final dt = entry['dt'];
      if (dt is! num) continue;

      final date = DateTime.fromMillisecondsSinceEpoch(dt.toInt() * 1000);
      final key = '${date.year}-${date.month}-${date.day}';
      byDay.putIfAbsent(key, () => []).add(entry);
    }

    final result = <DailyForecastModel>[];
    for (final slots in byDay.values) {
      double? min;
      double? max;
      var pop = 0.0;

      for (final slot in slots) {
        final main = slot['main'] as Map<String, dynamic>? ?? const {};
        final lo = (main['temp_min'] ?? main['temp']) as num?;
        final hi = (main['temp_max'] ?? main['temp']) as num?;
        if (lo != null) min = (min == null) ? lo.toDouble() : (lo < min ? lo.toDouble() : min);
        if (hi != null) max = (max == null) ? hi.toDouble() : (hi > max ? hi.toDouble() : max);

        final p = slot['pop'];
        if (p is num && p > pop) pop = p.toDouble();
      }

      // Kondisi harian diwakili slot terdekat ke pukul 12 siang. Memakai slot
      // pertama akan bias ke dini hari, sehingga hari yang cerah bisa terlabeli
      // "berawan" hanya karena kondisi jam 01.00.
      final representative = slots.reduce((a, b) {
        int distanceToNoon(Map<String, dynamic> s) {
          final h = DateTime.fromMillisecondsSinceEpoch(
            (s['dt'] as num).toInt() * 1000,
          ).hour;
          return (h - 12).abs();
        }

        return distanceToNoon(a) <= distanceToNoon(b) ? a : b;
      });

      final weatherList = representative['weather'] as List<dynamic>? ?? const [];
      final weather = weatherList.isNotEmpty
          ? weatherList.first as Map<String, dynamic>
          : const <String, dynamic>{};

      result.add(
        DailyForecastModel(
          date: DateTime.fromMillisecondsSinceEpoch(
            (representative['dt'] as num).toInt() * 1000,
          ),
          tempMin: min ?? 0,
          tempMax: max ?? 0,
          conditionMain: weather['main'] as String? ?? 'Clear',
          conditionDescription: weather['description'] as String? ?? 'Cerah',
          iconCode: weather['icon'] as String? ?? '01d',
          pop: pop,
        ),
      );
    }

    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }
}

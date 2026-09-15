import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';

class SettingsState {
  final bool isImperial; // false = Metric (°C, km/h), true = Imperial (°F, mph)
  final bool notificationsEnabled;
  final String themeMode; // 'system', 'light', 'dark'

  const SettingsState({
    required this.isImperial,
    required this.notificationsEnabled,
    required this.themeMode,
  });

  SettingsState copyWith({
    bool? isImperial,
    bool? notificationsEnabled,
    String? themeMode,
  }) {
    return SettingsState(
      isImperial: isImperial ?? this.isImperial,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SharedPreferences prefs;

  SettingsNotifier(this.prefs)
      : super(SettingsState(
          isImperial: prefs.getString(AppConstants.prefsUnitKey) == 'imperial',
          notificationsEnabled: prefs.getBool(AppConstants.prefsNotifKey) ?? true,
          themeMode: prefs.getString(AppConstants.prefsThemeKey) ?? 'system',
        ));

  Future<void> toggleUnit(bool isImperial) async {
    await prefs.setString(AppConstants.prefsUnitKey, isImperial ? 'imperial' : 'metric');
    state = state.copyWith(isImperial: isImperial);
  }

  Future<void> toggleNotifications(bool enabled) async {
    await prefs.setBool(AppConstants.prefsNotifKey, enabled);
    state = state.copyWith(notificationsEnabled: enabled);
  }

  Future<void> setThemeMode(String mode) async {
    await prefs.setString(AppConstants.prefsThemeKey, mode);
    state = state.copyWith(themeMode: mode);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in ProviderScope');
});

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});

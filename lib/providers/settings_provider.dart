import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize this in main()');
});

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeModeNotifier(prefs);
});

// 0: system, 1: light, 2: dark
class ThemeModeNotifier extends StateNotifier<int> {
  final SharedPreferences _prefs;
  
  ThemeModeNotifier(this._prefs) : super(_prefs.getInt('theme_mode') ?? 0);

  void setTheme(int mode) {
    _prefs.setInt('theme_mode', mode);
    state = mode;
  }
}

final saveLocationProvider = StateNotifierProvider<SaveLocationNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SaveLocationNotifier(prefs);
});

// true: Modifi folder, false: Ask every time (simulated via setting)
class SaveLocationNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  
  SaveLocationNotifier(this._prefs) : super(_prefs.getBool('save_modifi_folder') ?? true);

  void setLocation(bool toFolder) {
    _prefs.setBool('save_modifi_folder', toFolder);
    state = toFolder;
  }
}

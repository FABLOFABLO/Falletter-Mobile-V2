import 'package:falletter_mobile_v2/core/theme/app_theme_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeKey = 'appTheme';

String themeToString(AppTheme theme) =>
    theme == AppTheme.pink ? 'PINK' : theme == AppTheme.purple ? 'PURPLE' : 'BLUE';

AppTheme themeFromString(String? value) {
  switch (value?.toUpperCase()) {
    case 'PINK':
      return AppTheme.pink;
    case 'PURPLE':
      return AppTheme.purple;
    default:
      return AppTheme.blue;
  }
}

Future<AppTheme> loadSavedTheme() async {
  final prefs = await SharedPreferences.getInstance();
  return themeFromString(prefs.getString(_themeKey));
}

final bootThemeProvider = Provider<AppTheme>((ref) => AppTheme.blue);

final themeProvider = NotifierProvider<ThemeNotifier, AppTheme>(ThemeNotifier.new);

class ThemeNotifier extends Notifier<AppTheme> {
  @override
  AppTheme build() => ref.read(bootThemeProvider);

  void changeTheme(AppTheme theme) {
    state = theme;
    _persist(theme);
  }

  Future<void> _persist(AppTheme theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeToString(theme));
  }

  Future<void> clearSaved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_themeKey);
  }
}

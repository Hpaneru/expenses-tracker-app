import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/theme_mode.dart' as app_theme;
import 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  static const String _themeKey = 'theme_mode';
  final SharedPreferences _prefs;

  ThemeCubit(this._prefs) : super(ThemeState.initial()) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final themeModeString = _prefs.getString(_themeKey);
    if (themeModeString != null) {
      final themeMode = app_theme.ThemeMode.values.firstWhere(
        (mode) => mode.toString() == themeModeString,
        orElse: () => app_theme.ThemeMode.system,
      );
      emit(state.copyWith(themeMode: themeMode));
    }
  }

  Future<void> changeTheme(app_theme.ThemeMode themeMode) async {
    await _prefs.setString(_themeKey, themeMode.toString());
    emit(state.copyWith(themeMode: themeMode));
  }
}

import 'package:equatable/equatable.dart';
import '../../../core/constants/theme_mode.dart' as app_theme;

class ThemeState extends Equatable {
  final app_theme.ThemeMode themeMode;

  const ThemeState({required this.themeMode});

  factory ThemeState.initial() {
    return const ThemeState(themeMode: app_theme.ThemeMode.system);
  }

  ThemeState copyWith({app_theme.ThemeMode? themeMode}) {
    return ThemeState(themeMode: themeMode ?? this.themeMode);
  }

  @override
  List<Object?> get props => [themeMode];
}

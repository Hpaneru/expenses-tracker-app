import 'package:flutter/material.dart' hide ThemeMode;
import 'package:flutter/material.dart' as material show ThemeMode;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/theme_mode.dart' as app_theme;
import 'core/di/injector.dart';
import 'core/theme/app_theme.dart';
import 'features/expenses/bloc/expense_cubit.dart';
import 'features/expenses/screens/home_screen.dart';
import 'features/theme/bloc/theme_cubit.dart';
import 'features/theme/bloc/theme_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<ThemeCubit>()),
        BlocProvider(create: (context) => sl<ExpenseCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            title: 'Expense Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _getThemeMode(state.themeMode),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }

  material.ThemeMode _getThemeMode(app_theme.ThemeMode mode) {
    switch (mode) {
      case app_theme.ThemeMode.light:
        return material.ThemeMode.light;
      case app_theme.ThemeMode.dark:
        return material.ThemeMode.dark;
      case app_theme.ThemeMode.system:
        return material.ThemeMode.system;
    }
  }
}

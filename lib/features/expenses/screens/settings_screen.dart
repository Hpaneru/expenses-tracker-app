import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/theme_mode.dart' as app_theme;
import '../../theme/bloc/theme_cubit.dart';
import '../../theme/bloc/theme_state.dart';
import '../../ipo_result/screen/ipo_result_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Appearance',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, state) {
              return RadioGroup<app_theme.ThemeMode>(
                groupValue: state.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    context.read<ThemeCubit>().changeTheme(value);
                  }
                },
                child: Column(
                  children: app_theme.ThemeMode.values.map((mode) {
                    return RadioListTile<app_theme.ThemeMode>(
                      title: Text(mode.displayName),
                      subtitle: Text(_getThemeDescription(mode)),
                      value: mode,
                      secondary: Icon(mode.icon),
                    );
                  }).toList(),
                ),
              );
            },
          ),
          const Divider(),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Features',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('IPO Result Check'),
            subtitle: const Text('Check your IPO allotment results'),
            leading: const Icon(Icons.assessment_outlined),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const IPOResultScreen(),
                ),
              );
            },
          ),
          const Divider(),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'About',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('App Version'),
            subtitle: const Text('1.0.0'),
            leading: const Icon(Icons.info_outline),
          ),
          ListTile(
            title: const Text('Developer'),
            subtitle: const Text('Crafted with ❤️ by HP | Vibe Coding'),
            leading: const Icon(Icons.code),
          ),
        ],
      ),
    );
  }

  String _getThemeDescription(app_theme.ThemeMode mode) {
    switch (mode) {
      case app_theme.ThemeMode.light:
        return 'Use light theme';
      case app_theme.ThemeMode.dark:
        return 'Use dark theme';
      case app_theme.ThemeMode.system:
        return 'Follow system settings';
    }
  }
}

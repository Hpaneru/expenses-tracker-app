// Example of how to integrate the IPO Result feature in your main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/service_locator.dart';
import 'features/ipo_result/presentation/cubit/ipo_result_cubit.dart';
import 'features/ipo_result/screen/ipo_result_screen.dart';

void main() {
  // Initialize all dependencies
  setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expenses Tracker',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: BlocProvider<IpoResultCubit>(
        create: (context) => getIt<IpoResultCubit>(),
        child: const IPOResultScreen(),
      ),
    );
  }
}

// Alternative: If you want to provide the cubit at a higher level
// and reuse it across multiple screens:
class MyAppWithMultiProvider extends StatelessWidget {
  const MyAppWithMultiProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expenses Tracker',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<IpoResultCubit>(
            create: (context) => getIt<IpoResultCubit>(),
          ),
          // Add other cubits here as needed
        ],
        child: const IPOResultScreen(),
      ),
    );
  }
}

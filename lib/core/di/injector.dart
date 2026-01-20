import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/sources/expense_local_source.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/models/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../features/expenses/bloc/expense_cubit.dart';
import '../../features/expenses/bloc/add_expense_cubit.dart';
import '../../features/theme/bloc/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Core initialization
  await Hive.initFlutter();
  Hive.registerAdapter(ExpenseAdapter());
  Hive.registerAdapter(ExpenseCategoryAdapter());

  // SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // Data sources
  final expenseLocalDataSource = ExpenseLocalDataSource();
  await expenseLocalDataSource.init();
  sl.registerSingleton<ExpenseLocalDataSource>(expenseLocalDataSource);

  // Repositories
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(sl()),
  );

  // Cubits
  sl.registerFactory(() => ThemeCubit(sl()));
  sl.registerFactory(() => ExpenseCubit(sl()));
  sl.registerFactory(() => AddExpenseCubit(sl()));
}

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/sources/expense_local_source.dart';
import '../../data/sources/ipo_result_network.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../data/repositories/ipo_result_repo_impl.dart' as old_repo_impl;
import '../../domain/models/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/ipo_result_repo.dart' as old_repo;
import '../../features/ipo_result/bloc/ipo_result_cubit.dart' as old_cubit;
import '../../features/ipo_result/presentation/cubit/ipo_result_cubit.dart';
import '../../features/ipo_result/data/repositories/ipo_result_repository.dart';
import '../../features/ipo_result/data/sources/ipo_result_remote_source.dart';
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

  // Networking
  sl.registerLazySingleton<Dio>(() => Dio());

  // Data sources
  final expenseLocalDataSource = ExpenseLocalDataSource();
  await expenseLocalDataSource.init();
  sl.registerSingleton<ExpenseLocalDataSource>(expenseLocalDataSource);
  sl.registerLazySingleton<IpoResultNetwork>(() => IpoResultNetwork(sl()));

  // New IPO Result data source
  sl.registerLazySingleton<IpoResultRemoteSource>(
    () => IpoResultRemoteSourceImpl(dio: sl()),
  );

  // Repositories
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(sl()),
  );

  // Old IPO Result repository (for backward compatibility)
  sl.registerLazySingleton<old_repo.IpoResultRepository>(
    () => old_repo_impl.IpoResultRepositoryImpl(sl()),
  );

  // New IPO Result repository
  sl.registerLazySingleton<IpoResultRepository>(
    () => IpoResultRepositoryImpl(remoteSource: sl()),
  );

  // Cubits
  sl.registerFactory(() => ThemeCubit(sl()));
  sl.registerFactory(() => ExpenseCubit(sl()));
  sl.registerFactory(() => AddExpenseCubit(sl()));
  sl.registerFactory(() => old_cubit.IpoResultCubit(sl()));

  // New IPO Result Cubit
  sl.registerFactory(() => IpoResultCubit(repository: sl()));
}

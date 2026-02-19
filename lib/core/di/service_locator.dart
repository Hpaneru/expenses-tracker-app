import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../../features/ipoResult/data/repositories/ipo_result_repository.dart';
import '../../features/ipoResult/data/sources/ipo_result_remote_source.dart';
import '../../features/ipoResult/presentation/cubit/ipo_result_cubit.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // Dio
  getIt.registerSingleton<Dio>(
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    ),
  );

  // IPO Result Remote Source
  getIt.registerSingleton<IpoResultRemoteSource>(
    IpoResultRemoteSourceImpl(dio: getIt<Dio>()),
  );

  // IPO Result Repository
  getIt.registerSingleton<IpoResultRepository>(
    IpoResultRepositoryImpl(remoteSource: getIt<IpoResultRemoteSource>()),
  );

  // IPO Result Cubit
  getIt.registerSingleton<IpoResultCubit>(
    IpoResultCubit(repository: getIt<IpoResultRepository>()),
  );
}

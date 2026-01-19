import 'dart:async';

import 'package:fpdart/fpdart.dart';

import 'app_failure.dart';
import 'either_response.dart';

/// Base repository that wraps operations with standardized error handling.
/// Suitable for local/storage or API calls; map specific exceptions in overrides if needed.
abstract class BaseRepository {
  const BaseRepository();

  /// Wrap an async call and map errors to [AppFailure].
  Future<EitherResponse<T>> guard<T>(Future<T> Function() call) async {
    try {
      final result = await call();
      return Right(result);
    } on AppFailure catch (failure) {
      return Left(failure);
    } on Exception catch (e) {
      return Left(StorageFailure('Operation failed', cause: e));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error', cause: e));
    }
  }
}

import 'dart:async';

import 'package:dio/dio.dart';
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
    } on DioException catch (e) {
      return Left(NetworkFailure(_dioMessage(e), cause: e));
    } on AppFailure catch (failure) {
      return Left(failure);
    } on Exception catch (e) {
      return Left(StorageFailure('Operation failed', cause: e));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error', cause: e));
    }
  }

  String _dioMessage(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'Request timed out';
      case DioExceptionType.badResponse:
        final status = exception.response?.statusCode;
        return status == null
            ? 'Request failed'
            : 'Request failed ($status)';
      case DioExceptionType.connectionError:
        return 'No internet connection';
      case DioExceptionType.cancel:
        return 'Request cancelled';
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return exception.message ?? 'Network error';
    }
  }
}

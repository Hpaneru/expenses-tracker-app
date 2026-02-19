import '../../core/error/either_response.dart';

abstract class IpoResultRepository {
  Future<EitherResponse<Map<String, dynamic>>> fetchIpoResult({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
  });
}

import '../../core/error/base_repository.dart';
import '../../core/error/either_response.dart';
import '../../domain/repositories/ipo_result_repo.dart';
import '../sources/ipo_result_network.dart';

class IpoResultRepositoryImpl extends BaseRepository
    implements IpoResultRepository {
  final IpoResultNetwork network;

  IpoResultRepositoryImpl(this.network);

  @override
  Future<EitherResponse<Map<String, dynamic>>> fetchIpoResult({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
  }) async => guard(
    () => network.fetchIpoResult(
      endpoint: endpoint,
      queryParameters: queryParameters,
    ),
  );
}

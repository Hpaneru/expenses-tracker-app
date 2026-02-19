import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../models/ipo_result_response_model.dart';
import '../sources/ipo_result_remote_source.dart';

abstract class IpoResultRepository {
  Future<Either<Failure, IpoResultResponse>> fetchCompanyShares();
}

class IpoResultRepositoryImpl implements IpoResultRepository {
  final IpoResultRemoteSource remoteSource;

  IpoResultRepositoryImpl({required this.remoteSource});

  @override
  Future<Either<Failure, IpoResultResponse>> fetchCompanyShares() async {
    try {
      final result = await remoteSource.fetchCompanyShares();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}

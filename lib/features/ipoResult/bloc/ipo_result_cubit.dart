import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/ipo_result_repo.dart';
import 'ipo_result_state.dart';

class IpoResultCubit extends Cubit<IpoResultState> {
  final IpoResultRepository repository;

  IpoResultCubit(this.repository) : super(IpoResultState.initial());

  Future<void> checkIpoResult({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await repository.fetchIpoResult(
      endpoint: endpoint,
      queryParameters: queryParameters,
    );

    result.match(
      (failure) =>
          emit(state.copyWith(isLoading: false, error: failure.message)),
      (data) =>
          emit(state.copyWith(isLoading: false, data: data, clearError: true)),
    );
  }

  void reset() {
    emit(IpoResultState.initial());
  }
}

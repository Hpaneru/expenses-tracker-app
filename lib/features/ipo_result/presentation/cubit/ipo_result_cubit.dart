import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/ipo_result_response_model.dart';
import '../../data/repositories/ipo_result_repository.dart';

part 'ipo_result_state.dart';

class IpoResultCubit extends Cubit<IpoResultState> {
  final IpoResultRepository repository;

  IpoResultCubit({required this.repository}) : super(IpoResultInitial());

  Future<void> fetchCompanyShares() async {
    emit(IpoResultLoading());
    final result = await repository.fetchCompanyShares();

    result.fold(
      (failure) => emit(IpoResultError(message: failure.message)),
      (response) => emit(IpoResultCompanySharesLoaded(response: response)),
    );
  }

  void selectCompany(CompanyShare company) {
    if (state is IpoResultCompanySharesLoaded) {
      emit(
        IpoResultCompanySelected(
          response: (state as IpoResultCompanySharesLoaded).response,
          selectedCompany: company,
        ),
      );
    }
  }

  void setBoid(String boid) {
    if (state is IpoResultCompanySelected) {
      final currentState = state as IpoResultCompanySelected;
      emit(
        IpoResultCompanySelected(
          response: currentState.response,
          selectedCompany: currentState.selectedCompany,
          boid: boid,
        ),
      );
    }
  }
}

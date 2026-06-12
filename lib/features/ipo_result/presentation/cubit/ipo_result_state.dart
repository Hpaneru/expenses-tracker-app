part of 'ipo_result_cubit.dart';

abstract class IpoResultState {
  const IpoResultState();
}

class IpoResultInitial extends IpoResultState {
  const IpoResultInitial();
}

class IpoResultLoading extends IpoResultState {
  const IpoResultLoading();
}

class IpoResultCompanySharesLoaded extends IpoResultState {
  final IpoResultResponse response;

  const IpoResultCompanySharesLoaded({required this.response});
}

class IpoResultCompanySelected extends IpoResultState {
  final IpoResultResponse response;
  final CompanyShare selectedCompany;
  final String? boid;

  const IpoResultCompanySelected({
    required this.response,
    required this.selectedCompany,
    this.boid,
  });
}

class IpoResultError extends IpoResultState {
  final String message;

  const IpoResultError({required this.message});
}

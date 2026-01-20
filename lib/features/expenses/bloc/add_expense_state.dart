import 'package:equatable/equatable.dart';

class AddExpenseState extends Equatable {
  final bool isLoading;
  final String? error;
  final bool success;

  const AddExpenseState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });

  factory AddExpenseState.initial() {
    return const AddExpenseState(isLoading: false, error: null, success: false);
  }

  AddExpenseState copyWith({
    bool? isLoading,
    String? error,
    bool? success,
    bool clearError = false,
  }) {
    return AddExpenseState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, error, success];
}

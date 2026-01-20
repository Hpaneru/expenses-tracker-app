import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/repositories/expense_repository.dart';
import 'add_expense_state.dart';

class AddExpenseCubit extends Cubit<AddExpenseState> {
  final ExpenseRepository repository;

  AddExpenseCubit(this.repository) : super(AddExpenseState.initial());

  Future<void> addExpense(Expense expense) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await repository.addExpense(expense);

    result.match(
      (failure) =>
          emit(state.copyWith(isLoading: false, error: failure.message)),
      (_) => emit(
        state.copyWith(isLoading: false, success: true, clearError: true),
      ),
    );
  }

  Future<void> updateExpense(Expense expense) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await repository.updateExpense(expense);

    result.match(
      (failure) =>
          emit(state.copyWith(isLoading: false, error: failure.message)),
      (_) => emit(
        state.copyWith(isLoading: false, success: true, clearError: true),
      ),
    );
  }

  void resetState() {
    emit(AddExpenseState.initial());
  }
}

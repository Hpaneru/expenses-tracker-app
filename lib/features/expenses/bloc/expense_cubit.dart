import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/repositories/expense_repository.dart';
import 'expense_state.dart';

class ExpenseCubit extends Cubit<ExpenseState> {
  final ExpenseRepository repository;

  ExpenseCubit(this.repository) : super(ExpenseState.initial());

  Future<void> loadExpenses() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await repository.getAllExpenses();

    result.match(
      (failure) {
        emit(state.copyWith(isLoading: false, error: failure.message));
      },
      (expenses) {
        expenses.sort((a, b) => b.date.compareTo(a.date));

        final totalAmount = expenses.fold(
          0.0,
          (sum, expense) => sum + expense.amount,
        );

        emit(
          state.copyWith(
            expenses: expenses,
            isLoading: false,
            totalAmount: totalAmount,
          ),
        );

        applyFilter(state.filter);
      },
    );
  }

  Future<void> addExpense(Expense expense) async {
    final result = await repository.addExpense(expense);

    result.match(
      (failure) => emit(state.copyWith(error: failure.message)),
      (_) async => loadExpenses(),
    );
  }

  Future<void> updateExpense(Expense expense) async {
    final result = await repository.updateExpense(expense);
    result.match(
      (failure) => emit(state.copyWith(error: failure.message)),
      (_) async => loadExpenses(),
    );
  }

  Future<void> deleteExpense(String id) async {
    final result = await repository.deleteExpense(id);
    result.match(
      (failure) => emit(state.copyWith(error: failure.message)),
      (_) async => loadExpenses(),
    );
  }

  void applyFilter(ExpenseFilter filter, {DateTime? start, DateTime? end}) {
    final now = DateTime.now();
    List<Expense> filteredExpenses = state.expenses;

    switch (filter) {
      case ExpenseFilter.today:
        final startOfDay = DateTimeUtils.getStartOfDay(now);
        final endOfDay = DateTimeUtils.getEndOfDay(now);
        filteredExpenses = state.expenses.where((expense) {
          return expense.date.isAfter(startOfDay) &&
              expense.date.isBefore(endOfDay);
        }).toList();
        break;

      case ExpenseFilter.thisWeek:
        final startOfWeek = DateTimeUtils.getStartOfWeek(now);
        final endOfWeek = DateTimeUtils.getEndOfWeek(now);
        filteredExpenses = state.expenses.where((expense) {
          return expense.date.isAfter(startOfWeek) &&
              expense.date.isBefore(endOfWeek);
        }).toList();
        break;

      case ExpenseFilter.thisMonth:
        final startOfMonth = DateTimeUtils.getStartOfMonth(now);
        final endOfMonth = DateTimeUtils.getEndOfMonth(now);
        filteredExpenses = state.expenses.where((expense) {
          return expense.date.isAfter(startOfMonth) &&
              expense.date.isBefore(endOfMonth);
        }).toList();
        break;

      case ExpenseFilter.custom:
        if (start != null && end != null) {
          filteredExpenses = state.expenses.where((expense) {
            return expense.date.isAfter(start) && expense.date.isBefore(end);
          }).toList();
        }
        break;

      case ExpenseFilter.all:
        filteredExpenses = state.expenses;
        break;
    }

    // Apply category filter if set
    if (state.categoryFilter != null) {
      filteredExpenses = filteredExpenses
          .where((expense) => expense.category == state.categoryFilter)
          .toList();
    }

    final totalAmount = filteredExpenses.fold(
      0.0,
      (sum, expense) => sum + expense.amount,
    );

    emit(
      state.copyWith(
        filter: filter,
        expenses: filteredExpenses,
        startDate: start,
        endDate: end,
        totalAmount: totalAmount,
      ),
    );
  }

  void applyCategoryFilter(ExpenseCategory? category) {
    emit(
      state.copyWith(
        categoryFilter: category,
        clearCategoryFilter: category == null,
      ),
    );
    applyFilter(state.filter, start: state.startDate, end: state.endDate);
  }

  void clearFilters() {
    emit(
      state.copyWith(
        filter: ExpenseFilter.all,
        clearCategoryFilter: true,
        clearDateRange: true,
      ),
    );
    loadExpenses();
  }

  void searchExpenses(String query) {
    if (query.isEmpty) {
      applyFilter(state.filter);
      return;
    }

    final filteredExpenses = state.expenses.where((expense) {
      return expense.title.toLowerCase().contains(query.toLowerCase()) ||
          (expense.description?.toLowerCase().contains(query.toLowerCase()) ??
              false);
    }).toList();

    final totalAmount = filteredExpenses.fold(
      0.0,
      (sum, expense) => sum + expense.amount,
    );

    emit(state.copyWith(expenses: filteredExpenses, totalAmount: totalAmount));
  }
}

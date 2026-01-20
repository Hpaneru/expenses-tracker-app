import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../domain/models/expense.dart';
import '../../../domain/repositories/expense_repository.dart';
import 'expense_state.dart';

class ExpenseCubit extends Cubit<ExpenseState> {
  final ExpenseRepository repository;

  ExpenseCubit(this.repository) : super(ExpenseState.initial()) {
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await repository.getAllExpenses();

    result.match(
      (failure) =>
          emit(state.copyWith(isLoading: false, error: failure.message)),
      (expenses) {
        final sorted = List<Expense>.from(expenses)
          ..sort((a, b) => b.date.compareTo(a.date));

        _emitFiltered(
          allExpenses: sorted,
          filter: state.filter,
          categoryFilter: state.categoryFilter,
          startDate: state.startDate,
          endDate: state.endDate,
          searchQuery: state.searchQuery,
          isLoading: false,
          clearError: true,
        );
      },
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
    _emitFiltered(
      filter: filter,
      startDate: start,
      endDate: end,
      clearError: true,
    );
  }

  void applyCategoryFilter(ExpenseCategory? category) {
    _emitFiltered(categoryFilter: category, clearError: true);
  }

  void clearFilters() {
    _emitFiltered(
      filter: ExpenseFilter.all,
      categoryFilter: null,
      startDate: null,
      endDate: null,
      searchQuery: '',
      clearError: true,
    );
  }

  void searchExpenses(String query) {
    _emitFiltered(searchQuery: query.trim(), clearError: true);
  }

  void _emitFiltered({
    List<Expense>? allExpenses,
    ExpenseFilter? filter,
    ExpenseCategory? categoryFilter,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
    bool? isLoading,
    bool clearError = false,
  }) {
    final effectiveAllExpenses = allExpenses ?? state.allExpenses;
    final effectiveFilter = filter ?? state.filter;
    final effectiveCategoryFilter = categoryFilter ?? state.categoryFilter;
    final effectiveStartDate = startDate ?? state.startDate;
    final effectiveEndDate = endDate ?? state.endDate;
    final effectiveSearchQuery = searchQuery ?? state.searchQuery;

    var filtered = _applyDateFilter(
      effectiveAllExpenses,
      effectiveFilter,
      effectiveStartDate,
      effectiveEndDate,
    );

    if (effectiveCategoryFilter != null) {
      filtered = filtered
          .where((expense) => expense.category == effectiveCategoryFilter)
          .toList();
    }

    if (effectiveSearchQuery.isNotEmpty) {
      final query = effectiveSearchQuery.toLowerCase();
      filtered = filtered.where((expense) {
        final titleMatch = expense.title.toLowerCase().contains(query);
        final descriptionMatch =
            expense.description?.toLowerCase().contains(query) ?? false;
        return titleMatch || descriptionMatch;
      }).toList();
    }

    filtered.sort((a, b) => b.date.compareTo(a.date));

    final totalAmount = filtered.fold<double>(
      0.0,
      (sum, expense) => sum + expense.amount,
    );

    emit(
      state.copyWith(
        allExpenses: effectiveAllExpenses,
        expenses: filtered,
        filter: effectiveFilter,
        categoryFilter: effectiveCategoryFilter,
        startDate: effectiveFilter == ExpenseFilter.custom
            ? effectiveStartDate
            : null,
        endDate: effectiveFilter == ExpenseFilter.custom
            ? effectiveEndDate
            : null,
        searchQuery: effectiveSearchQuery,
        totalAmount: totalAmount,
        isLoading: isLoading ?? false,
        clearError: clearError,
        clearDateRange: effectiveFilter != ExpenseFilter.custom,
      ),
    );
  }

  List<Expense> _applyDateFilter(
    List<Expense> source,
    ExpenseFilter filter,
    DateTime? start,
    DateTime? end,
  ) {
    final now = DateTime.now();
    DateTime? rangeStart;
    DateTime? rangeEnd;

    switch (filter) {
      case ExpenseFilter.today:
        rangeStart = DateTimeUtils.getStartOfDay(now);
        rangeEnd = DateTimeUtils.getEndOfDay(now);
        break;
      case ExpenseFilter.thisWeek:
        final startOfWeek = DateTimeUtils.getStartOfWeek(now);
        final endOfWeek = DateTimeUtils.getEndOfWeek(now);
        rangeStart = DateTimeUtils.getStartOfDay(startOfWeek);
        rangeEnd = DateTimeUtils.getEndOfDay(endOfWeek);
        break;
      case ExpenseFilter.thisMonth:
        rangeStart = DateTimeUtils.getStartOfMonth(now);
        rangeEnd = DateTimeUtils.getEndOfMonth(now);
        break;
      case ExpenseFilter.custom:
        if (start != null && end != null) {
          rangeStart = DateTimeUtils.getStartOfDay(start);
          rangeEnd = DateTimeUtils.getEndOfDay(end);
        }
        break;
      case ExpenseFilter.all:
        return List<Expense>.from(source);
    }

    if (rangeStart == null || rangeEnd == null) {
      return List<Expense>.from(source);
    }

    return source
        .where(
          (expense) => _isWithinRange(expense.date, rangeStart!, rangeEnd!),
        )
        .toList();
  }

  bool _isWithinRange(DateTime date, DateTime start, DateTime end) {
    return !date.isBefore(start) && !date.isAfter(end);
  }
}

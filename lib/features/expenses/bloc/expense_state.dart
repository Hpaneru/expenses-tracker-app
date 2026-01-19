import 'package:equatable/equatable.dart';
import '../../../domain/models/expense.dart';

enum ExpenseFilter { all, today, thisWeek, thisMonth, custom }

class ExpenseState extends Equatable {
  final List<Expense> expenses;
  final bool isLoading;
  final String? error;
  final ExpenseFilter filter;
  final ExpenseCategory? categoryFilter;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalAmount;

  const ExpenseState({
    required this.expenses,
    this.isLoading = false,
    this.error,
    this.filter = ExpenseFilter.all,
    this.categoryFilter,
    this.startDate,
    this.endDate,
    this.totalAmount = 0.0,
  });

  factory ExpenseState.initial() {
    return const ExpenseState(
      expenses: [],
      isLoading: false,
      filter: ExpenseFilter.all,
    );
  }

  ExpenseState copyWith({
    List<Expense>? expenses,
    bool? isLoading,
    String? error,
    ExpenseFilter? filter,
    ExpenseCategory? categoryFilter,
    DateTime? startDate,
    DateTime? endDate,
    double? totalAmount,
    bool clearError = false,
    bool clearCategoryFilter = false,
    bool clearDateRange = false,
  }) {
    return ExpenseState(
      expenses: expenses ?? this.expenses,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      filter: filter ?? this.filter,
      categoryFilter: clearCategoryFilter
          ? null
          : (categoryFilter ?? this.categoryFilter),
      startDate: clearDateRange ? null : (startDate ?? this.startDate),
      endDate: clearDateRange ? null : (endDate ?? this.endDate),
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  @override
  List<Object?> get props => [
    expenses,
    isLoading,
    error,
    filter,
    categoryFilter,
    startDate,
    endDate,
    totalAmount,
  ];
}

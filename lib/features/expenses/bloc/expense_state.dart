import 'package:equatable/equatable.dart';
import '../../../domain/models/expense.dart';

enum ExpenseFilter { all, today, thisWeek, thisMonth, custom }

class ExpenseState extends Equatable {
  final List<Expense> allExpenses;
  final List<Expense> expenses;
  final bool isLoading;
  final String? error;
  final ExpenseFilter filter;
  final ExpenseCategory? categoryFilter;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalAmount;
  final String searchQuery;

  const ExpenseState({
    required this.allExpenses,
    required this.expenses,
    this.isLoading = false,
    this.error,
    this.filter = ExpenseFilter.all,
    this.categoryFilter,
    this.startDate,
    this.endDate,
    this.totalAmount = 0.0,
    this.searchQuery = '',
  });

  factory ExpenseState.initial() {
    return const ExpenseState(
      allExpenses: [],
      expenses: [],
      isLoading: false,
      filter: ExpenseFilter.all,
      searchQuery: '',
    );
  }

  ExpenseState copyWith({
    List<Expense>? allExpenses,
    List<Expense>? expenses,
    bool? isLoading,
    String? error,
    ExpenseFilter? filter,
    ExpenseCategory? categoryFilter,
    DateTime? startDate,
    DateTime? endDate,
    double? totalAmount,
    String? searchQuery,
    bool clearError = false,
    bool clearCategoryFilter = false,
    bool clearDateRange = false,
  }) {
    return ExpenseState(
      allExpenses: allExpenses ?? this.allExpenses,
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
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    allExpenses,
    expenses,
    isLoading,
    error,
    filter,
    categoryFilter,
    startDate,
    endDate,
    totalAmount,
    searchQuery,
  ];
}

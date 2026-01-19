import '../models/expense.dart';
import '../../core/error/either_response.dart';

abstract class ExpenseRepository {
  Future<EitherResponse<void>> addExpense(Expense expense);
  Future<EitherResponse<void>> updateExpense(Expense expense);
  Future<EitherResponse<void>> deleteExpense(String id);
  Future<EitherResponse<List<Expense>>> getAllExpenses();
  Future<EitherResponse<Expense?>> getExpenseById(String id);
  Future<EitherResponse<List<Expense>>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  );
  Future<EitherResponse<List<Expense>>> getExpensesByCategory(
    ExpenseCategory category,
  );
  Future<EitherResponse<double>> getTotalExpenses();
  Future<EitherResponse<Map<ExpenseCategory, double>>>
  getExpensesByCategories();
}

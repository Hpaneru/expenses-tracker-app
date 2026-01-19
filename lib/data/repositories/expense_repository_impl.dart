import '../../core/error/base_repository.dart';
import '../../core/error/either_response.dart';
import '../../domain/models/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../sources/expense_local_source.dart';

class ExpenseRepositoryImpl extends BaseRepository
    implements ExpenseRepository {
  final ExpenseLocalDataSource localDataSource;

  ExpenseRepositoryImpl(this.localDataSource);

  @override
  Future<EitherResponse<void>> addExpense(Expense expense) async =>
      guard(() => localDataSource.addExpense(expense));

  @override
  Future<EitherResponse<void>> deleteExpense(String id) async =>
      guard(() => localDataSource.deleteExpense(id));

  @override
  Future<EitherResponse<List<Expense>>> getAllExpenses() async =>
      guard(() => Future.value(localDataSource.getAllExpenses()));

  @override
  Future<EitherResponse<Expense?>> getExpenseById(String id) async =>
      guard(() => Future.value(localDataSource.getExpenseById(id)));

  @override
  Future<EitherResponse<List<Expense>>> getExpensesByCategory(
    ExpenseCategory category,
  ) async => guard(
    () => Future.value(localDataSource.getExpensesByCategory(category)),
  );

  @override
  Future<EitherResponse<List<Expense>>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) async => guard(
    () => Future.value(localDataSource.getExpensesByDateRange(start, end)),
  );

  @override
  Future<EitherResponse<double>> getTotalExpenses() async => guard(() async {
    final expenses = localDataSource.getAllExpenses();
    return expenses.fold<double>(0.0, (sum, expense) => sum + expense.amount);
  });

  @override
  Future<EitherResponse<void>> updateExpense(Expense expense) async =>
      guard(() => localDataSource.updateExpense(expense));

  @override
  Future<EitherResponse<Map<ExpenseCategory, double>>>
  getExpensesByCategories() async => guard(() async {
    final expenses = localDataSource.getAllExpenses();
    final Map<ExpenseCategory, double> categoryTotals = {};

    for (var expense in expenses) {
      categoryTotals[expense.category] =
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    return categoryTotals;
  });
}

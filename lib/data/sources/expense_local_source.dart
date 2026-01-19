import 'package:hive_ce/hive.dart';
import '../../domain/models/expense.dart';

class ExpenseLocalDataSource {
  static const String _boxName = 'expenses';
  Box<Expense>? _expenseBox;

  Future<void> init() async {
    _expenseBox = await Hive.openBox<Expense>(_boxName);
  }

  Box<Expense> get box {
    if (_expenseBox == null || !_expenseBox!.isOpen) {
      throw Exception('Expense box is not initialized');
    }
    return _expenseBox!;
  }

  Future<void> addExpense(Expense expense) async {
    await box.put(expense.id, expense);
  }

  Future<void> updateExpense(Expense expense) async {
    await box.put(expense.id, expense);
  }

  Future<void> deleteExpense(String id) async {
    await box.delete(id);
  }

  List<Expense> getAllExpenses() {
    return box.values.toList();
  }

  Expense? getExpenseById(String id) {
    return box.get(id);
  }

  List<Expense> getExpensesByDateRange(DateTime start, DateTime end) {
    return box.values.where((expense) {
      return expense.date.isAfter(start.subtract(const Duration(days: 1))) &&
          expense.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  List<Expense> getExpensesByCategory(ExpenseCategory category) {
    return box.values.where((expense) => expense.category == category).toList();
  }

  Future<void> clearAll() async {
    await box.clear();
  }
}

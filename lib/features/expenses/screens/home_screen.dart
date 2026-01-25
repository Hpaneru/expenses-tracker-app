import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../domain/models/expense.dart';
import '../bloc/expense_cubit.dart';
import '../bloc/expense_state.dart';
import '../widgets/expense_filter_chip.dart';
import '../widgets/expense_summary_card.dart';
import 'add_expense_screen.dart';
import 'settings_screen.dart';
import '../../../core/di/injector.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showCustomDateRangePicker(
    BuildContext context,
    ExpenseState state,
  ) async {
    DateTime? startDate =
        state.startDate ?? DateTime.now().subtract(const Duration(days: 30));
    DateTime? endDate = state.endDate ?? DateTime.now();

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: startDate, end: endDate),
    );

    if (picked != null) {
      if (context.mounted) {
        context.read<ExpenseCubit>().applyFilter(
          ExpenseFilter.custom,
          start: picked.start,
          end: picked.end,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ExpenseCubit>(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Expense Tracker'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            body: BlocBuilder<ExpenseCubit, ExpenseState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Column(
                  children: [
                    // Summary Card
                    ExpenseSummaryCard(
                      totalAmount: state.totalAmount,
                      expenseCount: state.expenses.length,
                    ),

                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search expenses...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    context.read<ExpenseCubit>().searchExpenses(
                                      '',
                                    );
                                  },
                                )
                              : null,
                        ),
                        onChanged: (value) {
                          context.read<ExpenseCubit>().searchExpenses(value);
                        },
                      ),
                    ),

                    // Filter Chips
                    SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          ExpenseFilterChip(
                            label: 'All',
                            isSelected: state.filter == ExpenseFilter.all,
                            onTap: () {
                              context.read<ExpenseCubit>().applyFilter(
                                ExpenseFilter.all,
                              );
                            },
                          ),
                          ExpenseFilterChip(
                            label: 'Today',
                            isSelected: state.filter == ExpenseFilter.today,
                            onTap: () {
                              context.read<ExpenseCubit>().applyFilter(
                                ExpenseFilter.today,
                              );
                            },
                          ),
                          ExpenseFilterChip(
                            label: 'This Week',
                            isSelected: state.filter == ExpenseFilter.thisWeek,
                            onTap: () {
                              context.read<ExpenseCubit>().applyFilter(
                                ExpenseFilter.thisWeek,
                              );
                            },
                          ),
                          ExpenseFilterChip(
                            label: 'This Month',
                            isSelected: state.filter == ExpenseFilter.thisMonth,
                            onTap: () {
                              context.read<ExpenseCubit>().applyFilter(
                                ExpenseFilter.thisMonth,
                              );
                            },
                          ),
                          ExpenseFilterChip(
                            label: 'Custom',
                            isSelected: state.filter == ExpenseFilter.custom,
                            onTap: () async {
                              await _showCustomDateRangePicker(context, state);
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Custom Date Range Display
                    if (state.filter == ExpenseFilter.custom &&
                        state.startDate != null &&
                        state.endDate != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Chip(
                              label: Text(
                                '${DateTimeUtils.formatDate(state.startDate!)} - ${DateTimeUtils.formatDate(state.endDate!)}',
                              ),
                              onDeleted: () {
                                context.read<ExpenseCubit>().clearFilters();
                              },
                            ),
                          ],
                        ),
                      ),

                    // Category Filter
                    if (state.categoryFilter != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Chip(
                              label: Text(state.categoryFilter!.displayName),
                              onDeleted: () {
                                context
                                    .read<ExpenseCubit>()
                                    .applyCategoryFilter(null);
                              },
                            ),
                          ],
                        ),
                      ),

                    // Expense List
                    Expanded(
                      child: state.expenses.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 80,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary
                                        .withValues(alpha: 0.3),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No expenses yet',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.secondary,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tap + to add your first expense',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 80),
                              itemCount: state.expenses.length,
                              itemBuilder: (context, index) {
                                final expense = state.expenses[index];
                                return _ExpenseItem(expense: expense);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () async {
                final expenseCubit = context.read<ExpenseCubit>();
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddExpenseScreen(),
                  ),
                );
                expenseCubit.loadExpenses();
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Expense'),
            ),
          );
        },
      ),
    );
  }
}

class _ExpenseItem extends StatelessWidget {
  final Expense expense;

  const _ExpenseItem({required this.expense});

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) async {
              await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => AddExpenseScreen(expense: expense),
                ),
              );

              if (context.mounted) {
                context.read<ExpenseCubit>().loadExpenses();
              }
            },
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: (_) {
              _showDeleteDialog(context);
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                expense.category.icon,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          title: Text(
            expense.title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(expense.category.displayName),
              const SizedBox(height: 2),
              Text(
                DateTimeUtils.getRelativeDate(expense.date),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          trailing: Text(
            DateTimeUtils.formatCurrency(expense.amount),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ExpenseCubit>().deleteExpense(expense.id);
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

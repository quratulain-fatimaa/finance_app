import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_app/core/utils/formatters.dart';
import 'package:finance_app/features/dashboard/presentation/widgets/category_pie_chart.dart';
import 'package:finance_app/features/dashboard/presentation/widgets/summary_card.dart';
import 'package:finance_app/features/dashboard/presentation/widgets/weekly_spend_bar_chart.dart';
import 'package:finance_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:finance_app/features/expenses/presentation/screens/add_edit_expense_screen.dart';
import 'package:finance_app/features/expenses/presentation/widgets/expense_list_item.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final expensesAsync = ref.watch(expensesProvider);
    final monthTotal = ref.watch(totalSpentThisMonthProvider);
    final todayTotal = ref.watch(totalSpentTodayProvider);
    final breakdown = ref.watch(categoryBreakdownThisMonthProvider);
    final weeklyData = ref.watch(last7DaysSpendProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditExpenseScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Something went wrong: $err')),
        data: (expenses) {
          final recent = expenses.take(5).toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(expensesProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    SummaryCard(
                      label: 'Spent This Month',
                      value: Formatters.currency(monthTotal),
                      icon: Icons.account_balance_wallet_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    SummaryCard(
                      label: 'Spent Today',
                      value: Formatters.currency(todayTotal),
                      icon: Icons.today_rounded,
                      color: const Color(0xFFFF7043),
                    ),
                    SummaryCard(
                      label: 'Total Transactions',
                      value: '${expenses.length}',
                      icon: Icons.receipt_long_rounded,
                      color: const Color(0xFF26A69A),
                    ),
                    SummaryCard(
                      label: 'Avg per Transaction',
                      value: expenses.isEmpty
                          ? Formatters.currency(0)
                          : Formatters.currency(
                              expenses.fold<double>(0, (s, e) => s + e.amount) /
                                  expenses.length,
                            ),
                      icon: Icons.bar_chart_rounded,
                      color: const Color(0xFFAB47BC),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Last 7 Days', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: WeeklySpendBarChart(data: weeklyData),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Spending by Category', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: CategoryPieChart(breakdown: breakdown),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Transactions', style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No transactions yet. Tap + to add one.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  ...recent.map((e) => ExpenseListItem(
                        expense: e,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AddEditExpenseScreen(existingExpense: e),
                          ),
                        ),
                        onDelete: () => ref
                            .read(expensesProvider.notifier)
                            .deleteExpense(e.id),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}

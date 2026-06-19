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
          final avgPerTransaction = expenses.isEmpty
              ? 0.0
              : expenses.fold<double>(0, (s, e) => s + e.amount) /
                  expenses.length;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(expensesProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                _SummaryGrid(
                  monthTotal: monthTotal,
                  todayTotal: todayTotal,
                  transactionCount: expenses.length,
                  avgPerTransaction: avgPerTransaction,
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
                Text('Recent Transactions', style: theme.textTheme.titleMedium),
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

/// 2x2 grid of [SummaryCard]s built from Rows of Expanded children instead
/// of GridView.count. A GridView with a fixed `childAspectRatio` forces
/// every cell to a specific height regardless of how much text/font-scale
/// the device actually needs, which is what caused the original overflow.
/// This version lets each row's height be determined by its own content,
/// so it can never run out of vertical room.
class _SummaryGrid extends StatelessWidget {
  final double monthTotal;
  final double todayTotal;
  final int transactionCount;
  final double avgPerTransaction;

  const _SummaryGrid({
    required this.monthTotal,
    required this.todayTotal,
    required this.transactionCount,
    required this.avgPerTransaction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SummaryCard(
                label: 'Spent This Month',
                value: Formatters.currency(monthTotal),
                icon: Icons.account_balance_wallet_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                label: 'Spent Today',
                value: Formatters.currency(todayTotal),
                icon: Icons.today_rounded,
                color: const Color(0xFFFF7043),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SummaryCard(
                label: 'Total Transactions',
                value: '$transactionCount',
                icon: Icons.receipt_long_rounded,
                color: const Color(0xFF26A69A),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                label: 'Avg per Transaction',
                value: Formatters.currency(avgPerTransaction),
                icon: Icons.bar_chart_rounded,
                color: const Color(0xFFAB47BC),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

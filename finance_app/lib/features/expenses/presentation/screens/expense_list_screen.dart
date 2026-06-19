import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_app/core/constants/app_constants.dart';
import 'package:finance_app/core/utils/formatters.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';
import 'package:finance_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:finance_app/features/expenses/presentation/screens/add_edit_expense_screen.dart';
import 'package:finance_app/features/expenses/presentation/widgets/expense_list_item.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  String _query = '';
  ExpenseCategory? _filterCategory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expensesAsync = ref.watch(expensesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Something went wrong: $err')),
        data: (expenses) {
          var filtered = expenses.where((e) {
            final matchesQuery = _query.isEmpty ||
                e.description.toLowerCase().contains(_query.toLowerCase());
            final matchesCategory =
                _filterCategory == null || e.category == _filterCategory;
            return matchesQuery && matchesCategory;
          }).toList();

          final grouped = <String, List<Expense>>{};
          for (final e in filtered) {
            final key = Formatters.dayMonthYear(e.date);
            grouped.putIfAbsent(key, () => []).add(e);
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search expenses...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: _filterCategory == null,
                        onSelected: (_) => setState(() => _filterCategory = null),
                      ),
                    ),
                    ...ExpenseCategory.values.map((cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat.label),
                            selected: _filterCategory == cat,
                            onSelected: (_) =>
                                setState(() => _filterCategory = cat),
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No expenses found.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: grouped.length,
                        itemBuilder: (context, index) {
                          final dateKey = grouped.keys.elementAt(index);
                          final items = grouped[dateKey]!;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 12, bottom: 4),
                                child: Text(
                                  dateKey,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              ...items.map((e) => ExpenseListItem(
                                    expense: e,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => AddEditExpenseScreen(
                                            existingExpense: e),
                                      ),
                                    ),
                                    onDelete: () => ref
                                        .read(expensesProvider.notifier)
                                        .deleteExpense(e.id),
                                  )),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditExpenseScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

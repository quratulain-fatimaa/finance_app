import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:finance_app/core/constants/app_constants.dart';
import 'package:finance_app/core/utils/formatters.dart';
import 'package:finance_app/features/expenses/data/datasources/expense_local_datasource.dart';
import 'package:finance_app/features/expenses/data/datasources/sample_expense_data.dart';
import 'package:finance_app/features/expenses/data/repositories/hive_expense_repository.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';
import 'package:finance_app/features/expenses/domain/repositories/expense_repository.dart';

/// --- Dependency injection ---
/// Swapping the repository implementation (e.g. for a remote API later,
/// or a fake in tests) only requires overriding this single provider.
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return HiveExpenseRepository(ExpenseLocalDataSource());
});

/// --- State ---
/// AsyncNotifier owns the canonical, in-memory list of expenses and is the
/// single place CRUD operations happen. Widgets never touch Hive directly.
class ExpensesNotifier extends AsyncNotifier<List<Expense>> {
  ExpenseRepository get _repo => ref.read(expenseRepositoryProvider);

  @override
  Future<List<Expense>> build() async {
    final result = await _repo.getAllExpenses();
    var data = result.when(success: (d) => d, error: (_) => <Expense>[]);

    if (data.isEmpty) {
      // First launch: seed with sample data for a populated demo.
      final samples = SampleExpenseData.generate();
      for (final e in samples) {
        await _repo.addExpense(e);
      }
      final seeded = await _repo.getAllExpenses();
      data = seeded.when(success: (d) => d, error: (_) => <Expense>[]);
    }
    return data;
  }

  /// Returns null on success, or a human-readable error message on failure.
  Future<String?> addExpense({
    required double amount,
    required ExpenseCategory category,
    required String description,
    required DateTime date,
    required PaymentMethod paymentMethod,
    bool isRecurring = false,
  }) async {
    final expense = Expense(
      id: const Uuid().v4(),
      amount: amount,
      category: category,
      description: description,
      date: date,
      paymentMethod: paymentMethod,
      isRecurring: isRecurring,
    );
    final result = await _repo.addExpense(expense);
    final errorMessage = result.when(
      success: (_) => null,
      error: (f) => f.message,
    );
    if (errorMessage == null) {
      ref.invalidateSelf();
      await future;
    }
    return errorMessage;
  }

  Future<String?> updateExpense(Expense expense) async {
    final result = await _repo.updateExpense(expense);
    final errorMessage = result.when(
      success: (_) => null,
      error: (f) => f.message,
    );
    if (errorMessage == null) {
      ref.invalidateSelf();
      await future;
    }
    return errorMessage;
  }

  Future<void> deleteExpense(String id) async {
    await _repo.deleteExpense(id);
    ref.invalidateSelf();
    await future;
  }
}

final expensesProvider =
    AsyncNotifierProvider<ExpensesNotifier, List<Expense>>(
  ExpensesNotifier.new,
);

/// --- Derived/computed providers ---
/// Keeping these as separate providers (rather than computing in the
/// widget tree) means Riverpod can memoize and only rebuild what changed.

final todayExpensesProvider = Provider<List<Expense>>((ref) {
  final expenses = ref.watch(expensesProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return expenses.where((e) => Formatters.isSameDay(e.date, now)).toList();
});

final thisMonthExpensesProvider = Provider<List<Expense>>((ref) {
  final expenses = ref.watch(expensesProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return expenses.where((e) => Formatters.isSameMonth(e.date, now)).toList();
});

final totalSpentThisMonthProvider = Provider<double>((ref) {
  final expenses = ref.watch(thisMonthExpensesProvider);
  return expenses.fold<double>(0, (sum, e) => sum + e.amount);
});

final totalSpentTodayProvider = Provider<double>((ref) {
  final expenses = ref.watch(todayExpensesProvider);
  return expenses.fold<double>(0, (sum, e) => sum + e.amount);
});

/// Category -> total amount, for the current month. Powers the pie chart.
final categoryBreakdownThisMonthProvider =
    Provider<Map<ExpenseCategory, double>>((ref) {
  final expenses = ref.watch(thisMonthExpensesProvider);
  final map = <ExpenseCategory, double>{};
  for (final e in expenses) {
    map[e.category] = (map[e.category] ?? 0) + e.amount;
  }
  return map;
});

/// Day -> total amount, for the last 7 days. Powers the weekly bar chart.
final last7DaysSpendProvider = Provider<List<(DateTime, double)>>((ref) {
  final expenses = ref.watch(expensesProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return List.generate(7, (i) {
    final day = now.subtract(Duration(days: 6 - i));
    final total = expenses
        .where((e) => Formatters.isSameDay(e.date, day))
        .fold<double>(0, (sum, e) => sum + e.amount);
    return (day, total);
  });
});

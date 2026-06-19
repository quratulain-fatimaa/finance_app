import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finance_app/core/errors/failure.dart';
import 'package:finance_app/core/utils/result.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';
import 'package:finance_app/features/expenses/domain/repositories/expense_repository.dart';
import 'package:finance_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:finance_app/features/expenses/presentation/screens/add_edit_expense_screen.dart';

/// In-memory fake so this widget test never touches real Hive/platform
/// channels — keeps the test fast and hermetic.
class FakeExpenseRepository implements ExpenseRepository {
  final List<Expense> _store = [];

  @override
  Future<Result<List<Expense>>> getAllExpenses() async => Success(_store);

  @override
  Future<Result<Expense>> addExpense(Expense expense) async {
    if (expense.amount <= 0) {
      return const Error(ValidationFailure('Amount must be greater than zero.'));
    }
    _store.add(expense);
    return Success(expense);
  }

  @override
  Future<Result<Expense>> updateExpense(Expense expense) async {
    _store.removeWhere((e) => e.id == expense.id);
    _store.add(expense);
    return Success(expense);
  }

  @override
  Future<Result<void>> deleteExpense(String id) async {
    _store.removeWhere((e) => e.id == id);
    return const Success(null);
  }

  @override
  Future<Result<void>> clearAll() async {
    _store.clear();
    return const Success(null);
  }
}

void main() {
  testWidgets('shows validation error when amount is empty', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
        ],
        child: const MaterialApp(home: AddEditExpenseScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Add Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid amount greater than 0'), findsOneWidget);
  });

  testWidgets('shows validation error when description is empty', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository()),
        ],
        child: const MaterialApp(home: AddEditExpenseScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '20');
    await tester.tap(find.widgetWithText(FilledButton, 'Add Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('submits successfully with valid amount and description',
      (tester) async {
    final fakeRepo = FakeExpenseRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const MaterialApp(home: AddEditExpenseScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '15.50');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'), 'Coffee');
    await tester.tap(find.widgetWithText(FilledButton, 'Add Expense'));
    await tester.pumpAndSettle();

    final all = (await fakeRepo.getAllExpenses())
        .when(success: (d) => d, error: (_) => <Expense>[]);
    expect(all.length, 1);
    expect(all.first.description, 'Coffee');
    expect(all.first.amount, 15.50);
  });
}

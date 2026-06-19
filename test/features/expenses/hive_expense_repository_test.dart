import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';
import 'package:finance_app/core/constants/app_constants.dart';
import 'package:finance_app/core/errors/failure.dart';
import 'package:finance_app/features/expenses/data/datasources/expense_local_datasource.dart';
import 'package:finance_app/features/expenses/data/models/expense_model.dart';
import 'package:finance_app/features/expenses/data/repositories/hive_expense_repository.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';

Expense _buildExpense({
  String id = '1',
  double amount = 25.0,
  ExpenseCategory category = ExpenseCategory.food,
  String description = 'Lunch',
  DateTime? date,
}) {
  return Expense(
    id: id,
    amount: amount,
    category: category,
    description: description,
    date: date ?? DateTime(2026, 1, 10),
    paymentMethod: PaymentMethod.card,
  );
}

void main() {
  setUp(() async {
    await setUpTestHive();
    Hive.registerAdapter(ExpenseModelAdapter());
    await Hive.openBox<ExpenseModel>(AppConstants.hiveExpenseBox);
  });

  tearDown(() async {
    await tearDownTestHive();
  });

  group('HiveExpenseRepository', () {
    test('addExpense persists and getAllExpenses retrieves it', () async {
      final repo = HiveExpenseRepository(ExpenseLocalDataSource());

      final addResult = await repo.addExpense(_buildExpense());
      expect(addResult.isSuccess, true);

      final all = (await repo.getAllExpenses())
          .when(success: (d) => d, error: (_) => <Expense>[]);
      expect(all.length, 1);
      expect(all.first.description, 'Lunch');
      expect(all.first.amount, 25.0);
    });

    test('addExpense rejects zero or negative amount', () async {
      final repo = HiveExpenseRepository(ExpenseLocalDataSource());
      final result = await repo.addExpense(_buildExpense(amount: 0));

      expect(result.isSuccess, false);
      result.when(
        success: (_) => fail('expected a failure'),
        error: (f) => expect(f, isA<ValidationFailure>()),
      );
    });

    test('addExpense rejects an empty/whitespace description', () async {
      final repo = HiveExpenseRepository(ExpenseLocalDataSource());
      final result = await repo.addExpense(_buildExpense(description: '   '));
      expect(result.isSuccess, false);
    });

    test('updateExpense overwrites the existing record', () async {
      final repo = HiveExpenseRepository(ExpenseLocalDataSource());
      await repo.addExpense(_buildExpense());

      final updateResult = await repo.updateExpense(
        _buildExpense(amount: 99.0, description: 'Dinner'),
      );
      expect(updateResult.isSuccess, true);

      final all = (await repo.getAllExpenses())
          .when(success: (d) => d, error: (_) => <Expense>[]);
      expect(all.length, 1);
      expect(all.first.amount, 99.0);
      expect(all.first.description, 'Dinner');
    });

    test('deleteExpense removes the record', () async {
      final repo = HiveExpenseRepository(ExpenseLocalDataSource());
      await repo.addExpense(_buildExpense());

      final deleteResult = await repo.deleteExpense('1');
      expect(deleteResult.isSuccess, true);

      final all = (await repo.getAllExpenses())
          .when(success: (d) => d, error: (_) => <Expense>[]);
      expect(all, isEmpty);
    });

    test('getAllExpenses returns results sorted by date descending', () async {
      final repo = HiveExpenseRepository(ExpenseLocalDataSource());
      await repo.addExpense(_buildExpense(
        id: 'a',
        description: 'Old',
        date: DateTime(2026, 1, 1),
      ));
      await repo.addExpense(_buildExpense(
        id: 'b',
        description: 'New',
        date: DateTime(2026, 1, 15),
      ));

      final all = (await repo.getAllExpenses())
          .when(success: (d) => d, error: (_) => <Expense>[]);
      expect(all.first.description, 'New');
      expect(all.last.description, 'Old');
    });

    test('clearAll empties the box', () async {
      final repo = HiveExpenseRepository(ExpenseLocalDataSource());
      await repo.addExpense(_buildExpense());

      final clearResult = await repo.clearAll();
      expect(clearResult.isSuccess, true);

      final all = (await repo.getAllExpenses())
          .when(success: (d) => d, error: (_) => <Expense>[]);
      expect(all, isEmpty);
    });
  });
}

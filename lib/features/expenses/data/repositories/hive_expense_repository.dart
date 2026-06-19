import 'package:finance_app/core/errors/failure.dart';
import 'package:finance_app/core/utils/result.dart';
import 'package:finance_app/features/expenses/data/datasources/expense_local_datasource.dart';
import 'package:finance_app/features/expenses/data/models/expense_model.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';
import 'package:finance_app/features/expenses/domain/repositories/expense_repository.dart';

/// Concrete implementation of [ExpenseRepository], backed by Hive.
/// Every method catches I/O exceptions and converts them into a typed
/// [Failure] so the UI never has to deal with raw exceptions.
class HiveExpenseRepository implements ExpenseRepository {
  final ExpenseLocalDataSource _dataSource;

  HiveExpenseRepository(this._dataSource);

  @override
  Future<Result<List<Expense>>> getAllExpenses() async {
    try {
      final models = _dataSource.getAll();
      final entities = models.map((m) => m.toEntity()).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return Success(entities);
    } catch (_) {
      return const Error(CacheFailure('Could not load expenses.'));
    }
  }

  @override
  Future<Result<Expense>> addExpense(Expense expense) async {
    if (expense.amount <= 0) {
      return const Error(ValidationFailure('Amount must be greater than zero.'));
    }
    if (expense.description.trim().isEmpty) {
      return const Error(ValidationFailure('Description cannot be empty.'));
    }
    try {
      await _dataSource.put(ExpenseModel.fromEntity(expense));
      return Success(expense);
    } catch (_) {
      return const Error(CacheFailure('Could not save expense.'));
    }
  }

  @override
  Future<Result<Expense>> updateExpense(Expense expense) async {
    if (expense.amount <= 0) {
      return const Error(ValidationFailure('Amount must be greater than zero.'));
    }
    try {
      await _dataSource.put(ExpenseModel.fromEntity(expense));
      return Success(expense);
    } catch (_) {
      return const Error(CacheFailure('Could not update expense.'));
    }
  }

  @override
  Future<Result<void>> deleteExpense(String id) async {
    try {
      await _dataSource.delete(id);
      return const Success(null);
    } catch (_) {
      return const Error(CacheFailure('Could not delete expense.'));
    }
  }

  @override
  Future<Result<void>> clearAll() async {
    try {
      await _dataSource.clear();
      return const Success(null);
    } catch (_) {
      return const Error(CacheFailure('Could not clear expenses.'));
    }
  }
}

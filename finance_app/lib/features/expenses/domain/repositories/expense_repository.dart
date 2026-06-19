import 'package:finance_app/core/utils/result.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';

/// Contract the domain layer depends on. The data layer provides the
/// concrete implementation (HiveExpenseRepository). This inversion is
/// what lets the presentation layer be tested with a fake repository.
abstract class ExpenseRepository {
  Future<Result<List<Expense>>> getAllExpenses();

  Future<Result<Expense>> addExpense(Expense expense);

  Future<Result<Expense>> updateExpense(Expense expense);

  Future<Result<void>> deleteExpense(String id);

  Future<Result<void>> clearAll();
}

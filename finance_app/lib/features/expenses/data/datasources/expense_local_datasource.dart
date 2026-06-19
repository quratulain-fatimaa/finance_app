import 'package:hive/hive.dart';
import 'package:finance_app/core/constants/app_constants.dart';
import 'package:finance_app/features/expenses/data/models/expense_model.dart';

/// Lowest-level wrapper around the Hive box. Knows nothing about
/// [Result]/[Failure] — it just throws on real I/O errors and lets the
/// repository above translate that into the app's error model.
class ExpenseLocalDataSource {
  Box<ExpenseModel> get _box =>
      Hive.box<ExpenseModel>(AppConstants.hiveExpenseBox);

  List<ExpenseModel> getAll() => _box.values.toList();

  Future<void> put(ExpenseModel model) => _box.put(model.id, model);

  Future<void> delete(String id) => _box.delete(id);

  Future<void> clear() => _box.clear();
}

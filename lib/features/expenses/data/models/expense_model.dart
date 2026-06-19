import 'package:hive/hive.dart';
import 'package:finance_app/core/constants/app_constants.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';

/// Data-layer model. Mirrors [Expense] but is annotated for Hive storage.
/// Kept separate from the domain entity so persistence concerns never
/// leak into business logic or the UI.
class ExpenseModel {
  final String id;
  final double amount;
  final int categoryIndex;
  final String description;
  final DateTime date;
  final int paymentMethodIndex;
  final bool isRecurring;

  const ExpenseModel({
    required this.id,
    required this.amount,
    required this.categoryIndex,
    required this.description,
    required this.date,
    required this.paymentMethodIndex,
    required this.isRecurring,
  });

  factory ExpenseModel.fromEntity(Expense e) => ExpenseModel(
        id: e.id,
        amount: e.amount,
        categoryIndex: e.category.index,
        description: e.description,
        date: e.date,
        paymentMethodIndex: e.paymentMethod.index,
        isRecurring: e.isRecurring,
      );

  Expense toEntity() => Expense(
        id: id,
        amount: amount,
        category: ExpenseCategory.values[categoryIndex],
        description: description,
        date: date,
        paymentMethod: PaymentMethod.values[paymentMethodIndex],
        isRecurring: isRecurring,
      );
}

/// Hand-written TypeAdapter. Writing this manually (rather than relying on
/// `hive_generator`) means the project runs immediately with
/// `flutter pub get` — no `build_runner` step required to get started.
/// typeId 0 is reserved for ExpenseModel; keep future adapters' ids unique.
class ExpenseModelAdapter extends TypeAdapter<ExpenseModel> {
  @override
  final int typeId = 0;

  @override
  ExpenseModel read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < fieldCount; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return ExpenseModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      categoryIndex: fields[2] as int,
      description: fields[3] as String,
      date: fields[4] as DateTime,
      paymentMethodIndex: fields[5] as int,
      isRecurring: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ExpenseModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.categoryIndex)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.paymentMethodIndex)
      ..writeByte(6)
      ..write(obj.isRecurring);
  }
}

import 'package:finance_app/core/constants/app_constants.dart';

/// Domain entity. Deliberately framework-agnostic — no Hive annotations,
/// no Flutter imports. The data layer maps to/from this; the presentation
/// layer only ever sees this type.
class Expense {
  final String id;
  final double amount;
  final ExpenseCategory category;
  final String description;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final bool isRecurring;

  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.paymentMethod,
    this.isRecurring = false,
  });

  Expense copyWith({
    String? id,
    double? amount,
    ExpenseCategory? category,
    String? description,
    DateTime? date,
    PaymentMethod? paymentMethod,
    bool? isRecurring,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }

  @override
  bool operator ==(Object other) => other is Expense && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

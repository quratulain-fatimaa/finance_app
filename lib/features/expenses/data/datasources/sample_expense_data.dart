import 'package:uuid/uuid.dart';
import 'package:finance_app/core/constants/app_constants.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';

/// Generates a believable spread of expenses across the last ~60 days
/// so the dashboard and charts aren't empty on first launch.
/// Used only when the local box is empty (see expense_providers.dart).
class SampleExpenseData {
  static const _uuid = Uuid();

  static List<Expense> generate({DateTime? now}) {
    final today = now ?? DateTime.now();
    final entries = <(int daysAgo, ExpenseCategory cat, double amount, String desc, PaymentMethod pm)>[
      (0, ExpenseCategory.food, 12.50, 'Coffee & breakfast', PaymentMethod.card),
      (1, ExpenseCategory.transport, 8.00, 'Ride to office', PaymentMethod.digitalWallet),
      (1, ExpenseCategory.food, 24.30, 'Groceries', PaymentMethod.card),
      (2, ExpenseCategory.entertainment, 15.99, 'Streaming subscription', PaymentMethod.card),
      (3, ExpenseCategory.utilities, 60.00, 'Electricity bill', PaymentMethod.bankTransfer),
      (4, ExpenseCategory.shopping, 89.99, 'New shoes', PaymentMethod.card),
      (5, ExpenseCategory.food, 18.40, 'Dinner with friends', PaymentMethod.cash),
      (6, ExpenseCategory.health, 35.00, 'Pharmacy', PaymentMethod.card),
      (7, ExpenseCategory.rent, 850.00, 'Monthly rent', PaymentMethod.bankTransfer),
      (8, ExpenseCategory.transport, 45.00, 'Fuel', PaymentMethod.card),
      (9, ExpenseCategory.food, 9.75, 'Lunch', PaymentMethod.cash),
      (10, ExpenseCategory.education, 120.00, 'Online course', PaymentMethod.card),
      (12, ExpenseCategory.entertainment, 32.00, 'Movie night', PaymentMethod.digitalWallet),
      (13, ExpenseCategory.food, 21.10, 'Groceries', PaymentMethod.card),
      (15, ExpenseCategory.travel, 210.00, 'Train tickets', PaymentMethod.bankTransfer),
      (17, ExpenseCategory.utilities, 28.50, 'Internet bill', PaymentMethod.bankTransfer),
      (18, ExpenseCategory.shopping, 64.20, 'Home decor', PaymentMethod.card),
      (20, ExpenseCategory.food, 14.00, 'Coffee shop', PaymentMethod.cash),
      (22, ExpenseCategory.health, 75.00, 'Dentist visit', PaymentMethod.card),
      (25, ExpenseCategory.transport, 8.50, 'Bus pass', PaymentMethod.digitalWallet),
      (28, ExpenseCategory.food, 26.80, 'Groceries', PaymentMethod.card),
      (30, ExpenseCategory.rent, 850.00, 'Monthly rent', PaymentMethod.bankTransfer),
      (33, ExpenseCategory.entertainment, 19.99, 'Concert ticket', PaymentMethod.card),
      (36, ExpenseCategory.other, 40.00, 'Gift for friend', PaymentMethod.cash),
      (40, ExpenseCategory.food, 17.60, 'Takeout dinner', PaymentMethod.digitalWallet),
      (45, ExpenseCategory.utilities, 55.00, 'Water bill', PaymentMethod.bankTransfer),
      (50, ExpenseCategory.shopping, 130.00, 'Winter jacket', PaymentMethod.card),
      (55, ExpenseCategory.transport, 50.00, 'Fuel', PaymentMethod.card),
      (58, ExpenseCategory.food, 22.00, 'Groceries', PaymentMethod.card),
    ];

    return entries.map((e) {
      final (daysAgo, cat, amount, desc, pm) = e;
      return Expense(
        id: _uuid.v4(),
        amount: amount,
        category: cat,
        description: desc,
        date: today.subtract(Duration(days: daysAgo)),
        paymentMethod: pm,
      );
    }).toList();
  }
}

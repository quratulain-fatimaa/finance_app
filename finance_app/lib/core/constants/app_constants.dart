import 'package:flutter/material.dart';

/// Static, app-wide constant values.
/// Centralizing these avoids magic strings scattered across features.
class AppConstants {
  AppConstants._();

  static const String hiveExpenseBox = 'expenses_box';
  static const String hiveSettingsBox = 'settings_box';

  static const String currencySymbol = r'$';
}

/// Categories an expense can belong to.
/// Kept as an enum (not free text) so the UI, charts, and filters
/// all stay in sync with a single source of truth.
enum ExpenseCategory {
  food,
  shopping,
  health,
  education,
  transport,
  utilities,
  rent,
  entertainment,
  travel,
  other,
}

extension ExpenseCategoryX on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.health:
        return 'Health';
      case ExpenseCategory.education:
        return 'Education';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.utilities:
        return 'Utilities';
      case ExpenseCategory.rent:
        return 'Rent';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.travel:
        return 'Travel';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return Icons.restaurant_rounded;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_rounded;
      case ExpenseCategory.health:
        return Icons.local_hospital_rounded;
      case ExpenseCategory.education:
        return Icons.school_rounded;
      case ExpenseCategory.transport:
        return Icons.directions_car_rounded;
      case ExpenseCategory.utilities:
        return Icons.bolt_rounded;
      case ExpenseCategory.rent:
        return Icons.home_rounded;
      case ExpenseCategory.entertainment:
        return Icons.movie_rounded;
      case ExpenseCategory.travel:
        return Icons.flight_rounded;
      case ExpenseCategory.other:
        return Icons.more_horiz_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.food:
        return const Color(0xFFFF7043);
      case ExpenseCategory.shopping:
        return const Color(0xFFAB47BC);
      case ExpenseCategory.health:
        return const Color(0xFFEF5350);
      case ExpenseCategory.education:
        return const Color(0xFF42A5F5);
      case ExpenseCategory.transport:
        return const Color(0xFF26A69A);
      case ExpenseCategory.utilities:
        return const Color(0xFFFFB300);
      case ExpenseCategory.rent:
        return const Color(0xFF8D6E63);
      case ExpenseCategory.entertainment:
        return const Color(0xFFEC407A);
      case ExpenseCategory.travel:
        return const Color(0xFF5C6BC0);
      case ExpenseCategory.other:
        return const Color(0xFF78909C);
    }
  }
}

/// How an expense was paid for.
enum PaymentMethod { cash, card, bankTransfer, digitalWallet, other }

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.digitalWallet:
        return 'Digital Wallet';
      case PaymentMethod.other:
        return 'Other';
    }
  }
}

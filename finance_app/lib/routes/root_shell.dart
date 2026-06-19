import 'package:flutter/material.dart';
import 'package:finance_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:finance_app/features/expenses/presentation/screens/expense_list_screen.dart';

/// Bottom-nav shell. Only two tabs in this slice (Dashboard, Expenses) —
/// Budgets/Income/Goals/Reports tabs are the natural next features to add,
/// each following the same feature-folder pattern as `expenses/`.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _screens = [
    DashboardScreen(),
    ExpenseListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Expenses',
          ),
        ],
      ),
    );
  }
}

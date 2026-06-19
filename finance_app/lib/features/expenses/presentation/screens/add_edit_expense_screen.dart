import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_app/core/constants/app_constants.dart';
import 'package:finance_app/features/expenses/domain/entities/expense.dart';
import 'package:finance_app/features/expenses/presentation/providers/expense_providers.dart';

/// Single screen for both creating and editing an expense.
/// Pass [existingExpense] to edit; omit it to create a new one.
class AddEditExpenseScreen extends ConsumerStatefulWidget {
  final Expense? existingExpense;

  const AddEditExpenseScreen({super.key, this.existingExpense});

  @override
  ConsumerState<AddEditExpenseScreen> createState() =>
      _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends ConsumerState<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late ExpenseCategory _category;
  late PaymentMethod _paymentMethod;
  late DateTime _date;
  bool _isRecurring = false;
  bool _isSubmitting = false;

  bool get _isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingExpense;
    _amountController =
        TextEditingController(text: e != null ? e.amount.toStringAsFixed(2) : '');
    _descriptionController = TextEditingController(text: e?.description ?? '');
    _category = e?.category ?? ExpenseCategory.food;
    _paymentMethod = e?.paymentMethod ?? PaymentMethod.card;
    _date = e?.date ?? DateTime.now();
    _isRecurring = e?.isRecurring ?? false;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final amount = double.parse(_amountController.text.trim());
    final notifier = ref.read(expensesProvider.notifier);

    final String? error;
    if (_isEditing) {
      error = await notifier.updateExpense(widget.existingExpense!.copyWith(
        amount: amount,
        category: _category,
        description: _descriptionController.text.trim(),
        date: _date,
        paymentMethod: _paymentMethod,
        isRecurring: _isRecurring,
      ));
    } else {
      error = await notifier.addExpense(
        amount: amount,
        category: _category,
        description: _descriptionController.text.trim(),
        date: _date,
        paymentMethod: _paymentMethod,
        isRecurring: _isRecurring,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Expense' : 'Add Expense'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                await ref
                    .read(expensesProvider.notifier)
                    .deleteExpense(widget.existingExpense!.id);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: r'$ ',
              ),
              validator: (value) {
                final parsed = double.tryParse((value ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 20),
            Text('Category', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ExpenseCategory.values.map((cat) {
                final selected = cat == _category;
                return ChoiceChip(
                  label: Text(cat.label),
                  avatar: Icon(cat.icon, size: 16),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Payment Method', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PaymentMethod.values.map((pm) {
                final selected = pm == _paymentMethod;
                return ChoiceChip(
                  label: Text(pm.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _paymentMethod = pm),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(
                '${_date.day}/${_date.month}/${_date.year}',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.calendar_today_rounded),
              onTap: _pickDate,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Recurring expense'),
              value: _isRecurring,
              onChanged: (v) => setState(() => _isRecurring = v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: SafeArea(
          top: false,
          child: FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isEditing ? 'Save Changes' : 'Add Expense'),
          ),
        ),
      ),
    );
  }
}

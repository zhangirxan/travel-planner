import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../trip_extras.dart';
import '../trip_validators.dart';

IconData categoryIcon(ExpenseCategory c) => switch (c) {
  ExpenseCategory.stay => Icons.hotel_outlined,
  ExpenseCategory.food => Icons.restaurant_outlined,
  ExpenseCategory.transport => Icons.flight_outlined,
  ExpenseCategory.fun => Icons.celebration_outlined,
  ExpenseCategory.other => Icons.receipt_long_outlined,
};

// money already spent on the trip; the BudgetCard shows the total
class ExpensesCard extends StatelessWidget {
  const ExpensesCard({
    super.key,
    required this.expenses,
    required this.onChanged,
  });

  final List<Expense> expenses;
  final ValueChanged<List<Expense>> onChanged;

  Future<void> _add(BuildContext context) async {
    final e = await showDialog<Expense>(
      context: context,
      builder: (_) => const _ExpenseDialog(),
    );
    if (e != null) onChanged([...expenses, e]);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < expenses.length; i++)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: c.secondaryContainer,
                child: Icon(
                  categoryIcon(expenses[i].category),
                  color: c.onSecondaryContainer,
                  size: 20,
                ),
              ),
              title: Text(expenses[i].title),
              subtitle: Text(expenses[i].category.label),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(money(expenses[i].amount)),
                  IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.close),
                    onPressed: () => onChanged([...expenses]..removeAt(i)),
                  ),
                ],
              ),
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Add an expense'),
            onTap: () => _add(context),
          ),
        ],
      ),
    );
  }
}

class _ExpenseDialog extends StatefulWidget {
  const _ExpenseDialog();

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  var _category = ExpenseCategory.food;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _done() {
    if (!(_form.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      Expense(
        _title.text.trim(),
        double.parse(_amount.text.trim().replaceAll(' ', '')),
        category: _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New expense'),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                autofocus: true,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'What for'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Say what it was' : null,
              ),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  suffixText: '₸',
                ),
                validator: validateExpense,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in ExpenseCategory.values)
                    ChoiceChip(
                      showCheckmark: false, // it covered the icon
                      avatar: Icon(categoryIcon(cat), size: 18),
                      label: Text(cat.label),
                      selected: cat == _category,
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _done, child: const Text('Add')),
      ],
    );
  }
}

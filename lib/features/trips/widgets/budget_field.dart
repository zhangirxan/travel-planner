import 'package:flutter/material.dart';

import '../trip_validators.dart';

class BudgetField extends StatelessWidget {
  const BudgetField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Budget', suffixText: '₸'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      validator: validateBudget,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    );
  }
}

import 'package:flutter/material.dart';

// a sentence and an action; a ListView so pull-to-refresh still works on it
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    final action = onAction;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
      children: [
        Icon(icon, size: 56, color: Theme.of(context).hintColor),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (label != null && action != null) ...[
          const SizedBox(height: 16),
          Center(
            child: FilledButton.tonal(onPressed: action, child: Text(label)),
          ),
        ],
      ],
    );
  }
}

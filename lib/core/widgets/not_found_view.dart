import 'package:flutter/material.dart';

// 404: the thing is gone on the server; going back is the only useful action
class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off,
            size: 56,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(
            'This is gone from the server',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (nav.canPop()) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: nav.pop, child: const Text('Go back')),
          ],
        ],
      ),
    );
  }
}

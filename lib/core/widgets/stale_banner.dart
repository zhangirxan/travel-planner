import 'package:flutter/material.dart';

// the thin strip above a list when the data came from the cache
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, this.savedAt, required this.onRetry});

  final DateTime? savedAt;
  final VoidCallback onRetry;

  // "saved 2 h ago" without a package
  static String age(DateTime savedAt, DateTime now) {
    final d = now.difference(savedAt);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final saved = savedAt;
    final text = saved == null
        ? 'Saved data · no connection'
        : 'Saved ${age(saved, DateTime.now())} · no connection';
    return Material(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 8),
        child: Row(
          children: [
            Icon(Icons.cloud_off, size: 18, color: colors.onTertiaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

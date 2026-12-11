import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/format.dart';
import '../../money/rates_repository.dart';
import '../trip.dart';

// budget, how much of it is spent, and what it is in dollars / local money
class BudgetCard extends StatefulWidget {
  const BudgetCard(this.trip, {super.key});

  final Trip trip;

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  late final Future<Map<String, double>>? _rates;

  @override
  void initState() {
    super.initState();
    // optional: widget tests run without it
    _rates = context.read<RatesRepository?>()?.fromTenge();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.trip;
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final over = t.budget > 0 && t.spent > t.budget;
    final share = t.budget > 0 ? (t.spent / t.budget).clamp(0.0, 1.0) : 0.0;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, color: c.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(money(t.budget), style: text.titleLarge)),
                if (t.nights > 0)
                  Text(
                    '${money(t.budget / t.nights)} a night',
                    style: text.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 10,
                color: over ? c.error : c.primary,
                backgroundColor: c.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              over
                  ? 'Spent ${money(t.spent)} — ${money(t.spent - t.budget)} over'
                  : 'Spent ${money(t.spent)} · ${money(t.budget - t.spent)} left',
              style: text.bodyMedium?.copyWith(color: over ? c.error : null),
            ),
            if (_rates case final rates?) _Converted(rates, t),
          ],
        ),
      ),
    );
  }
}

// "≈ 990 USD · 77 000 RUB"; nothing at all if the rates can't be loaded
class _Converted extends StatelessWidget {
  const _Converted(this.rates, this.trip);

  final Future<Map<String, double>> rates;
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, double>>(
      future: rates,
      builder: (context, snapshot) {
        final r = snapshot.data;
        if (r == null || trip.budget == 0) return const SizedBox.shrink();
        final codes = {'USD', ?currencyOf(trip.countryCode)}.toList();
        final parts = [
          for (final code in codes)
            if (r[code] case final rate?) moneyIn(trip.budget * rate, code),
        ];
        if (parts.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Icon(
                Icons.currency_exchange,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '≈ ${parts.join(' · ')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

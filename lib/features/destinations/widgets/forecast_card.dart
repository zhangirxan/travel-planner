import 'package:flutter/material.dart';

import '../forecast.dart';

class ForecastCard extends StatelessWidget {
  const ForecastCard(this.forecast, {super.key});

  final Forecast forecast;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${forecast.temperature.round()}°C · ${forecast.description}',
              style: text.headlineSmall,
            ),
            Text(
              'Wind ${forecast.windSpeed.round()} km/h',
              style: text.bodySmall,
            ),
            const Divider(height: 24),
            for (final d in forecast.days)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(_days[d.date.weekday - 1])),
                    Text('${d.min.round()}° / ${d.max.round()}°'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../forecast.dart';

// WMO weather code -> an icon. here, not in Forecast: the model has no Flutter
IconData weatherIcon(int code) => switch (code) {
  0 => Icons.wb_sunny_outlined,
  1 || 2 => Icons.wb_cloudy_outlined,
  3 => Icons.cloud_outlined,
  45 || 48 => Icons.foggy,
  (>= 51 && <= 67) || (>= 80 && <= 82) => Icons.umbrella_outlined,
  (>= 71 && <= 77) || 85 || 86 => Icons.ac_unit,
  >= 95 => Icons.thunderstorm_outlined,
  _ => Icons.help_outline,
};

class ForecastCard extends StatelessWidget {
  const ForecastCard(this.forecast, {super.key});

  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSecondaryContainer;
    final text = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(weatherIcon(forecast.weatherCode), size: 56, color: on),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${forecast.temperature.round()}${forecast.unit}',
                        style: text.displaySmall?.copyWith(color: on),
                      ),
                      Text(
                        '${forecast.description} · wind '
                        '${forecast.windSpeed.round()} km/h',
                        style: text.bodyMedium?.copyWith(color: on),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // a long trip: the days scroll sideways
            // 3 days fill the width; a long trip's days scroll sideways
            LayoutBuilder(
              builder: (context, box) {
                final n = forecast.days.length;
                final w = n == 0 ? 64.0 : (box.maxWidth / n).clamp(64.0, 200.0);
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final d in forecast.days)
                        SizedBox(
                          width: w,
                          child: _Day(d.date, d.min, d.max, d.code),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// one column of the week: Fri / -5° / -8°
class _Day extends StatelessWidget {
  const _Day(this.date, this.min, this.max, this.code);

  final DateTime date;
  final double min;
  final double max;
  final int? code;

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSecondaryContainer;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          '${_names[date.weekday - 1]} ${date.day}',
          style: text.labelMedium?.copyWith(color: on),
        ),
        if (code case final c?) ...[
          const SizedBox(height: 4),
          Icon(weatherIcon(c), size: 20, color: on),
        ],
        const SizedBox(height: 4),
        Text(
          '${max.round()}°',
          style: text.titleSmall?.copyWith(
            color: on,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          '${min.round()}°',
          style: text.bodySmall?.copyWith(color: on.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}

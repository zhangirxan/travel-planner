import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/api_error_view.dart';
import '../forecast.dart';
import 'forecast_card.dart';

// the weather block of the city screen: spinner, error with Retry, or the card
class ForecastSection extends StatelessWidget {
  const ForecastSection({
    super.key,
    required this.future,
    required this.onRetry,
  });

  final Future<Forecast> future; // created by the screen once, not here
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Forecast>(
      future: future,
      builder: (context, snapshot) {
        final error = snapshot.error;
        if (error is ApiException) {
          return SizedBox(
            height: 220,
            child: ApiErrorView(error, onRetry: onRetry),
          );
        }
        final forecast = snapshot.data;
        if (forecast == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return ForecastCard(forecast);
      },
    );
  }
}

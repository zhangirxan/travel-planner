import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/loading_view.dart';
import 'trips_model.dart';
import 'widgets/status_chips.dart';
import 'widgets/trips_list.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key, required this.onExplore});

  // switches the bottom bar to Explore, where trips are started
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      body: Column(
        children: [
          StatusChips(selected: m.filter, onSelected: m.setFilter),
          Expanded(child: _Body(onExplore: onExplore)),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripsModel>();
    if (m.loading) return const LoadingView();
    final error = m.error;
    // my own data: no cache, an honest offline view with the last error
    if (error != null) return ApiErrorView(error, onRetry: m.load);
    final trips = m.visible;
    if (m.items.isEmpty) {
      return EmptyView(
        icon: Icons.luggage_outlined,
        text: 'No trips yet',
        actionLabel: 'Find a city',
        onAction: onExplore,
      );
    }
    if (trips.isEmpty) {
      return EmptyView(
        icon: Icons.filter_alt_off,
        text: 'No ${m.filter?.label.toLowerCase()} trips',
        actionLabel: 'Show all',
        onAction: () => m.setFilter(null),
      );
    }
    return RefreshIndicator(onRefresh: m.load, child: TripsList(trips));
  }
}

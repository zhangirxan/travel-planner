import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import '../trips/trips_model.dart';
import '../trips/widgets/next_trip_card.dart';
import 'destinations_model.dart';
import 'widgets/destinations_list.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  // created once with the State, disposed with it
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    context.read<DestinationsModel>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final model = context.read<DestinationsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Search a city',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close),
                  onPressed: _clear,
                ),
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              onChanged: model.onQueryChanged, // debounced in the model
              onSubmitted: model.search, // Done: search now
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          Expanded(child: _Results(onClear: _clear)),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final m = context.watch<DestinationsModel>();
    if (m.loading) return const LoadingView();
    final error = m.error;
    if (error != null) return ApiErrorView(error, onRetry: m.retry);
    // first launch: nothing typed yet, say what to do
    if (m.query.isEmpty) {
      // the countdown to my nearest trip, from the trips server
      final next = context.watch<TripsModel>().next;
      if (next != null) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            NextTripCard(next),
            const SizedBox(height: 32),
            const Icon(Icons.travel_explore, size: 40),
            const SizedBox(height: 8),
            const Text(
              'Search a city to plan the next one',
              textAlign: TextAlign.center,
            ),
          ],
        );
      }
      return const EmptyView(
        icon: Icons.travel_explore,
        text: 'Search a city to start planning a trip',
      );
    }
    if (m.items.isEmpty) {
      return EmptyView(
        icon: Icons.location_off,
        // the API only knows Latin names: "москва" finds nothing, "moscow" does
        text: RegExp('[а-яёәғқңөұүһі]', caseSensitive: false).hasMatch(m.query)
            ? 'No city called "${m.query}". Try the name in English'
            : 'No city called "${m.query}"',
        actionLabel: 'Clear the search',
        onAction: onClear,
      );
    }
    return Column(
      children: [
        if (m.fromCache) StaleBanner(savedAt: m.savedAt, onRetry: m.retry),
        Expanded(
          child: RefreshIndicator(
            onRefresh: m.retry,
            child: DestinationsList(m.items),
          ),
        ),
      ],
    );
  }
}

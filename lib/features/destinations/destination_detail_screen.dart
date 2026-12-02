import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/format.dart';
import '../../core/links.dart';
import '../../core/routes.dart';
import '../../core/widgets/api_error_view.dart';
import '../trips/trip.dart';
import '../trips/trips_model.dart';
import 'destination.dart';
import 'destinations_model.dart';
import 'forecast.dart';
import 'widgets/forecast_card.dart';

class DestinationDetailScreen extends StatefulWidget {
  const DestinationDetailScreen(this.destination, {super.key});

  final Destination destination;

  @override
  State<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  // a field set once in initState: a rebuild must not ask for the weather again
  late Future<Forecast> _forecast;

  @override
  void initState() {
    super.initState();
    _forecast = _load();
  }

  Future<Forecast> _load() =>
      context.read<DestinationsModel>().forecastFor(widget.destination);

  void _retry() => setState(() => _forecast = _load());

  Future<void> _openMap() async {
    final d = widget.destination;
    final ok = await openLink(mapLink(d.latitude, d.longitude));
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('No app can open this')));
  }

  Future<void> _plan() async {
    final now = DateTime.now();
    // a date, not "now + 7 days" with the time of day in it
    final draft = Trip.draft(
      widget.destination,
      start: DateTime(now.year, now.month, now.day + 7),
    );
    final saved = await Navigator.of(context)
        .pushNamed(Routes.tripForm, arguments: draft);
    if (saved is! Trip || !mounted) return; // Back without saving -> null
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Trip to ${saved.cityName} saved')));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;
    // the join: my trips (CRUD server) for this city (public catalogue)
    final mine = context.watch<TripsModel>().tripsFor(d.id);
    return Scaffold(
      appBar: AppBar(title: Text('${d.flag} ${d.name}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _plan,
        icon: const Icon(Icons.add),
        label: const Text('Plan a trip'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text(d.subtitle, style: Theme.of(context).textTheme.titleMedium),
          if (d.population case final p?) Text('Population $p'),
          if (d.timezone case final tz?) Text('Time zone $tz'),
          const SizedBox(height: 12),
          FutureBuilder<Forecast>(
            future: _forecast,
            builder: (context, snapshot) {
              final error = snapshot.error;
              if (error is ApiException) {
                return SizedBox(
                  height: 220,
                  child: ApiErrorView(error, onRetry: _retry),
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
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.map_outlined),
            title: const Text('Open in OpenStreetMap'),
            onTap: _openMap,
          ),
          const Divider(),
          Text(
            mine.isEmpty
                ? 'No trips here yet'
                : 'Your trips here: ${mine.length}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final t in mine)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.luggage_outlined),
              title: Text('${t.nights} nights · ${t.status.label}'),
              subtitle: Text(ymd(t.startDate)),
              onTap: () =>
                  Navigator.of(context).pushNamed(Routes.trip, arguments: t),
            ),
        ],
      ),
    );
  }
}

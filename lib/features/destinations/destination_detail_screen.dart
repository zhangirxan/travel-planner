import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/links.dart';
import '../../core/widgets/info_row.dart';
import '../../core/routes.dart';
import '../settings/settings_model.dart';
import '../trips/trip.dart';
import '../trips/trips_model.dart';
import 'destination.dart';
import 'destinations_model.dart';
import 'forecast.dart';
import 'widgets/city_facts.dart';
import 'widgets/forecast_section.dart';
import 'widgets/photo_app_bar.dart';
import 'widgets/trips_here.dart';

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

  Future<Forecast> _load() => context.read<DestinationsModel>().forecastFor(
    widget.destination,
    fahrenheit: context.read<SettingsModel?>()?.fahrenheit ?? false,
  );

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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _plan,
        icon: const Icon(Icons.add),
        label: const Text('Plan a trip'),
      ),
      body: CustomScrollView(
        slivers: [
          PhotoAppBar(place: d, title: '${d.flag} ${d.name}'),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            sliver: SliverList.list(
              children: [
                CityFacts(d, onOpenMap: _openMap),
                const SectionTitle('Weather now'),
                ForecastSection(future: _forecast, onRetry: _retry),
                const SectionTitle('Your trips here'),
                TripsHere(mine),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

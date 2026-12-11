import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/info_row.dart';
import '../../core/routes.dart';
import '../destinations/destinations_model.dart';
import '../destinations/forecast.dart';
import '../destinations/widgets/photo_app_bar.dart';
import '../destinations/widgets/forecast_card.dart';
import '../settings/settings_model.dart';
import 'confirm_delete.dart';
import 'trip.dart';
import 'widgets/trip_facts.dart';
import 'trips_model.dart';

// a trip from my server + the weather of its city from the public API
class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen(this.trip, {super.key});

  final Trip trip;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late Trip _trip = widget.trip;
  late Future<Forecast> _forecast;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _forecast = context.read<DestinationsModel>().forecastFor(
      _trip.place,
      fahrenheit: context.read<SettingsModel?>()?.fahrenheit ?? false,
    );
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _edit({bool duplicate = false}) async {
    final arg = duplicate ? _trip.copyWith(clearId: true) : _trip;
    final saved = await Navigator.of(context)
        .pushNamed(Routes.tripForm, arguments: arg);
    if (saved is! Trip || !mounted) return;
    if (duplicate) {
      _say('Copy saved');
    } else {
      setState(() => _trip = saved);
    }
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, _trip) || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.read<TripsModel>().remove(_trip);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException {
      if (!mounted) return;
      setState(() => _busy = false);
      _say('Could not delete, try again');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _trip;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          PhotoAppBar(
            place: t.place,
            title: '${t.place.flag} ${t.cityName}',
            actions: _actions(),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(
              children: [
                TripFacts(t),
                if (t.notes case final n? when n.trim().isNotEmpty) ...[
                  const SectionTitle('Notes'),
                  TripNotes(n),
                ],
                const SectionTitle('Weather now'),
                FutureBuilder<Forecast>(
                  future: _forecast,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const ListTile(
                        leading: Icon(Icons.cloud_off),
                        title: Text('Weather is not available offline'),
                      );
                    }
                    final f = snapshot.data;
                    if (f == null) return const LinearProgressIndicator();
                    return ForecastCard(f);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _actions() => [
    IconButton(
      tooltip: 'Duplicate',
      icon: const Icon(Icons.copy),
      onPressed: _busy ? null : () => _edit(duplicate: true),
    ),
    IconButton(
      tooltip: 'Edit',
      icon: const Icon(Icons.edit),
      onPressed: _busy ? null : _edit,
    ),
    IconButton(
      tooltip: 'Delete',
      icon: const Icon(Icons.delete_outline),
      onPressed: _busy ? null : _delete,
    ),
  ];
}

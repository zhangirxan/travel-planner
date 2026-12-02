import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../destinations/destinations_screen.dart';
import '../settings/settings_screen.dart';
import '../trips/trips_model.dart';
import '../trips/trips_screen.dart';

// three tabs; IndexedStack keeps each tab's state (the search text, scroll)
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const DestinationsScreen(),
          TripsScreen(onExplore: () => _go(0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.travel_explore),
            label: 'Explore',
          ),
          NavigationDestination(icon: _TripsBadge(), label: 'My trips'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class _TripsBadge extends StatelessWidget {
  const _TripsBadge();

  @override
  Widget build(BuildContext context) {
    // select: only the count matters here. A filter change or a reload that
    // gives the same count does not rebuild the badge
    final upcoming = context.select<TripsModel, int>((m) => m.upcomingCount);
    return Badge(
      isLabelVisible: upcoming > 0,
      label: Text('$upcoming'),
      child: const Icon(Icons.luggage_outlined),
    );
  }
}

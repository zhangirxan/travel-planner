import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/info_row.dart';
import '../auth/auth_model.dart';
import 'dev_host_tile.dart';
import 'profile_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (yes ?? false) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final error = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const _PhotoCard(),
          const SectionTitle('Preferences'),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  value: s.dark,
                  onChanged: s.setDark,
                ),
                ListTile(
                  leading: const Icon(Icons.thermostat),
                  title: const Text('Units'),
                  trailing: SegmentedButton<bool>(
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('°C')),
                      ButtonSegment(value: true, label: Text('°F')),
                    ],
                    selected: {s.fahrenheit},
                    onSelectionChanged: (v) => s.setFahrenheit(v.first),
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('App'),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pushNamed(Routes.about),
                ),
                // a tester's tool, never compiled into a release build
                if (kDebugMode) const DevHostTile(),
                ListTile(
                  leading: Icon(Icons.logout, color: error),
                  title: Text('Sign out', style: TextStyle(color: error)),
                  onTap: () => _signOut(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// the big avatar on top; a tap opens the camera / gallery screen
class _PhotoCard extends StatelessWidget {
  const _PhotoCard();

  @override
  Widget build(BuildContext context) {
    final avatar = context.select<SettingsModel, String?>((s) => s.avatarPath);
    final hasPhoto = avatar != null && File(avatar).existsSync();
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen())),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: hasPhoto ? FileImage(File(avatar)) : null,
                child: hasPhoto ? null : const Icon(Icons.person, size: 40),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profile photo', style: text.titleLarge),
                    Text(
                      'Tap to take one or pick from the gallery',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.photo_camera_outlined),
            ],
          ),
        ),
      ),
    );
  }
}

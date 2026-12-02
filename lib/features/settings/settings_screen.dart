import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../auth/auth_model.dart';
import '../trips/trip_status.dart';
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
    final avatar = s.avatarPath;
    final hasPhoto = avatar != null && File(avatar).existsSync();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage: hasPhoto ? FileImage(File(avatar)) : null,
              child: hasPhoto ? null : const Icon(Icons.person),
            ),
            title: const Text('Profile photo'),
            subtitle: const Text('Camera or gallery'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: s.dark,
            onChanged: s.setDark,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<TripStatus?>(
              initialValue: s.defaultFilter,
              decoration: const InputDecoration(
                labelText: 'My trips open with',
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('All trips')),
                for (final t in TripStatus.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: s.setDefaultFilter,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).pushNamed(Routes.about),
          ),
          // a tester's tool, never compiled into a release build
          if (kDebugMode) const DevHostTile(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

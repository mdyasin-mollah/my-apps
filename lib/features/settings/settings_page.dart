import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  final VoidCallback onTheme;
  const SettingsPage({super.key, required this.onTheme});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
    children: [
      const Text('Settings', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      const Text('Make Nova feel like yours.', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 28),
      Card(
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Appearance'),
            subtitle: const Text('Switch between light and dark mode'),
            trailing: FilledButton.tonal(onPressed: onTheme, child: const Text('Toggle')),
          ),
          const Divider(height: 1),
          const ListTile(
            leading: Icon(Icons.notifications_none_rounded),
            title: Text('Notifications'),
            subtitle: Text('Coming soon'),
            trailing: Icon(Icons.chevron_right_rounded),
          ),
          const Divider(height: 1),
          const ListTile(
            leading: Icon(Icons.lock_outline_rounded),
            title: Text('Privacy & security'),
            subtitle: Text('Coming soon'),
            trailing: Icon(Icons.chevron_right_rounded),
          ),
        ]),
      ),
    ],
  );
}

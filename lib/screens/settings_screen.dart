import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/core.dart';
import '../providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text('Settings', style: t.headlineMedium),
        const SizedBox(height: 16),
        Glass(
          padding: EdgeInsets.zero,
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.location_on_rounded),
              title: const Text('Location'),
              subtitle: Text(s.place.label),
            ),
            const Divider(height: 1, color: Colors.white12),
            SwitchListTile(
              secondary: const Icon(Icons.thermostat_rounded),
              title: const Text('Fahrenheit (°F)'),
              subtitle: const Text('Also switches wind to mph'),
              value: s.fahrenheit,
              onChanged: ref.read(settingsProvider.notifier).setFahrenheit,
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Text('About', style: t.titleMedium?.copyWith(color: Colors.white70)),
        const SizedBox(height: 8),
        Glass(
          padding: EdgeInsets.zero,
          child: Column(children: [
            const ListTile(
              leading: Icon(Icons.cloud_rounded),
              title: Text('Weather'),
              subtitle: Text('Version 1.0.0'),
            ),
            const Divider(height: 1, color: Colors.white12),
            const ListTile(
              leading: ClipOval(
                child: Image(
                  image: AssetImage('assets/app_icon.png'),
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text('Built by Valentine'),
            ),
            const Divider(height: 1, color: Colors.white12),
            ListTile(
              leading: const Icon(Icons.link_rounded),
              title: const Text('GitHub'),
              subtitle: const Text('Flutter-applications-'),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () => launchUrl(
                Uri.parse('https://github.com/twesigyepastor6-val/Flutter-applications-'),
                mode: LaunchMode.externalApplication,
              ),
            ),
            const Divider(height: 1, color: Colors.white12),
            const ListTile(
              leading: Icon(Icons.info_outline_rounded),
              title: Text('Weather data'),
              subtitle: Text('Open-Meteo.com'),
            ),
          ]),
        ),
      ],
    );
  }
}

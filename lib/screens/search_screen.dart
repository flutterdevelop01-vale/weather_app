import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../core/core.dart';
import '../models/weather.dart';
import '../providers/providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  Timer? _debounce;
  List<Place> _results = [];
  bool _loading = false;
  int _searchGeneration = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    final generation = ++_searchGeneration;
    if (q.trim().length < 2) {
      setState(() {
        _results = [];
        _loading = false;
      });
      return;
    }
    _debounce = Timer(400.ms, () async {
      setState(() => _loading = true);
      try {
        final r = await ref.read(serviceProvider).search(q.trim());
        if (mounted && generation == _searchGeneration) {
          setState(() => _results = r);
        }
      } catch (_) {
        if (mounted && generation == _searchGeneration) {
          _snack('Search failed. Check your connection.');
        }
      } finally {
        if (mounted && generation == _searchGeneration) {
          setState(() => _loading = false);
        }
      }
    });
  }

  void _select(Place p) {
    ref.read(settingsProvider.notifier).setPlace(p);
    ref.read(tabProvider.notifier).set(0);
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _locate() async {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      if (mounted) _snack('Location permission denied.');
      return;
    }
    try {
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) _select(Place('Current location', '', pos.latitude, pos.longitude));
    } catch (_) {
      if (mounted) _snack("Couldn't get your location.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text('Search', style: t.headlineMedium),
        const SizedBox(height: 16),
        Glass(
          radius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TextField(
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search city',
              border: InputBorder.none,
              icon: const Icon(Icons.search_rounded),
              suffixIcon: _loading
                  ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            onPressed: _locate,
            icon: const Icon(Icons.my_location_rounded),
            label: const Text('Use my location'),
          ),
        ),
        const SizedBox(height: 16),
        for (final p in _results)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Glass(
              radius: 20,
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.location_city_rounded),
                title: Text(p.name),
                subtitle: Text(p.country),
                onTap: () => _select(p),
              ),
            ).animate().fadeIn().slideY(begin: 0.1),
          ),
      ],
    );
  }
}

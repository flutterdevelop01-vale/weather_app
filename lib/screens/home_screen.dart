import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/core.dart';
import '../models/weather.dart';
import '../providers/providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);
    final f = ref.watch(settingsProvider.select((s) => s.fahrenheit));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(weatherProvider.future),
      child: weather.when(
        data: (d) => _Content(d, f),
        loading: () => const _Skeleton(),
        error: (e, _) => _Error(onRetry: () => ref.invalidate(weatherProvider)),
      ),
    );
  }
}

const _pad = EdgeInsets.fromLTRB(20, 12, 20, 110);

class _Content extends StatelessWidget {
  const _Content(this.d, this.f);
  final Weather d;
  final bool f;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final (label, icon) = describe(d.code, day: d.isDay);
    final today = d.daily.isEmpty
        ? Daily(DateTime.now(), d.temp, d.temp, d.code, d.rain)
        : d.daily.first;
    final wind = f ? '${(d.wind * 0.621).round()} mph' : '${d.wind.round()} km/h';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _pad,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.location_on_rounded, size: 18),
          const SizedBox(width: 6),
          Text(d.city, style: t.titleLarge),
        ]),
        Center(child: Text(DateFormat('EEEE, d MMM').format(DateTime.now()), style: t.bodyMedium?.copyWith(color: Colors.white70))),
        const SizedBox(height: 20),
        Column(children: [
          Icon(icon, size: 84, color: Colors.white)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: -5, end: 5, duration: 2200.ms, curve: Curves.easeInOut),
          Text(fmtTemp(d.temp, f), style: t.displayLarge?.copyWith(fontSize: 100, fontWeight: FontWeight.w300, height: 1.1)),
          Text(label, style: t.titleLarge),
          const SizedBox(height: 4),
          Text('H ${fmtTemp(today.max, f)}  ·  L ${fmtTemp(today.min, f)}  ·  Feels ${fmtTemp(d.feels, f)}',
              style: t.bodyMedium?.copyWith(color: Colors.white70)),
        ]),
        const SizedBox(height: 24),
        Glass(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _Stat(Icons.water_drop_rounded, 'Humidity', '${d.humidity}%'),
            _Stat(Icons.air_rounded, 'Wind', wind),
            _Stat(Icons.umbrella_rounded, 'Rain', '${d.rain}%'),
          ]),
        ),
        const SizedBox(height: 16),
        _HourlyCard(d, f),
        const SizedBox(height: 16),
        _DailyCard(d, f),
      ].animate(interval: 90.ms).fadeIn(duration: 450.ms).slideY(begin: 0.08, curve: Curves.easeOut),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) => Column(children: [
        Icon(icon, size: 22, color: Colors.white70),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60)),
      ]);
}

class _HourlyCard extends StatelessWidget {
  const _HourlyCard(this.d, this.f);
  final Weather d;
  final bool f;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Glass(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text('HOURLY FORECAST', style: t.labelMedium?.copyWith(color: Colors.white60, letterSpacing: 1.2)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: d.hourly.length,
            separatorBuilder: (_, __) => const SizedBox(width: 22),
            itemBuilder: (_, i) {
              final h = d.hourly[i];
              final night = h.time.hour < 6 || h.time.hour >= 19;
              return Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(i == 0 ? 'Now' : DateFormat.j().format(h.time), style: t.bodySmall?.copyWith(color: Colors.white70)),
                Icon(describe(h.code, day: !night).$2, size: 26),
                Text(fmtTemp(h.temp, f), style: t.titleMedium),
                Text(h.rain > 0 ? '${h.rain}%' : '', style: t.labelSmall?.copyWith(color: Colors.lightBlueAccent)),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard(this.d, this.f);
  final Weather d;
  final bool f;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (d.daily.isEmpty) {
      return Glass(
        child: Text(
          'No 7-day forecast available',
          style: t.bodyMedium?.copyWith(color: Colors.white70),
        ),
      );
    }
    final lo = d.daily.map((e) => e.min).reduce((a, b) => a < b ? a : b);
    final hi = d.daily.map((e) => e.max).reduce((a, b) => a > b ? a : b);
    final span = (hi - lo) == 0 ? 1 : hi - lo;

    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('7-DAY FORECAST', style: t.labelMedium?.copyWith(color: Colors.white60, letterSpacing: 1.2)),
        const SizedBox(height: 8),
        for (var i = 0; i < d.daily.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(children: [
              SizedBox(width: 56, child: Text(i == 0 ? 'Today' : DateFormat('EEE').format(d.daily[i].date), style: t.titleSmall)),
              Icon(describe(d.daily[i].code).$2, size: 22),
              SizedBox(
                width: 40,
                child: Text(d.daily[i].rain > 0 ? '${d.daily[i].rain}%' : '',
                    textAlign: TextAlign.center, style: t.labelSmall?.copyWith(color: Colors.lightBlueAccent)),
              ),
              SizedBox(width: 34, child: Text(fmtTemp(d.daily[i].min, f), textAlign: TextAlign.right, style: t.bodyMedium?.copyWith(color: Colors.white60))),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: LayoutBuilder(builder: (_, c) {
                    final left = (d.daily[i].min - lo) / span * c.maxWidth;
                    final width = ((d.daily[i].max - d.daily[i].min) / span * c.maxWidth).clamp(6.0, c.maxWidth);
                    return Stack(children: [
                      Container(height: 5, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(3))),
                      Positioned(
                        left: left.clamp(0.0, c.maxWidth - width),
                        child: Container(
                          height: 5,
                          width: width,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: const LinearGradient(colors: [Color(0xFF7DD3FC), Color(0xFFFDBA74)]),
                          ),
                        ),
                      ),
                    ]);
                  }),
                ),
              ),
              SizedBox(width: 34, child: Text(fmtTemp(d.daily[i].max, f), style: t.bodyMedium)),
            ]),
          ),
      ]),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: _pad,
        children: [
          const SizedBox(height: 40),
          for (final h in [150.0, 90.0, 140.0, 300.0])
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Glass(child: SizedBox(height: h, width: double.infinity)),
            ),
        ].animate(onPlay: (c) => c.repeat()).shimmer(duration: 1400.ms, color: Colors.white24),
      );
}

class _Error extends StatelessWidget {
  const _Error({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: _pad,
        children: [
          const SizedBox(height: 120),
          const Icon(Icons.cloud_off_rounded, size: 72, color: Colors.white70),
          const SizedBox(height: 16),
          Text("Couldn't load the forecast", textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          const Text('Check your connection and try again.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          Center(child: FilledButton.tonalIcon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry'))),
        ],
      );
}

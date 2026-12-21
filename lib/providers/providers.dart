import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';

final prefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError());
final serviceProvider = Provider((_) => WeatherService());

class SettingsState {
  const SettingsState({required this.fahrenheit, required this.place});
  final bool fahrenheit;
  final Place place;
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final p = ref.read(prefsProvider);
    final name = p.getString('place_name');
    return SettingsState(
      fahrenheit: p.getBool('fahrenheit') ?? false,
      place: name == null
          ? Place.kampala
          : Place(name, p.getString('place_country') ?? '',
              p.getDouble('place_lat') ?? 0, p.getDouble('place_lon') ?? 0),
    );
  }

  void setFahrenheit(bool v) {
    ref.read(prefsProvider).setBool('fahrenheit', v);
    state = SettingsState(fahrenheit: v, place: state.place);
  }

  void setPlace(Place pl) {
    final p = ref.read(prefsProvider);
    p.setString('place_name', pl.name);
    p.setString('place_country', pl.country);
    p.setDouble('place_lat', pl.lat);
    p.setDouble('place_lon', pl.lon);
    state = SettingsState(fahrenheit: state.fahrenheit, place: pl);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

class TabNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void set(int i) => state = i;
}

final tabProvider = NotifierProvider<TabNotifier, int>(TabNotifier.new);

final weatherProvider = FutureProvider<Weather>((ref) {
  final place = ref.watch(settingsProvider.select((s) => s.place));
  return ref.watch(serviceProvider).fetch(place);
});

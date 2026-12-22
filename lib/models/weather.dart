import 'package:material_ui/material_ui.dart';

double _n(dynamic v) => v is num ? v.toDouble() : 0;
int _i(dynamic v) => v is num ? v.toInt() : 0;
dynamic _at(dynamic values, int index) =>
    values is List && index < values.length ? values[index] : null;

T? _requiredMap<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is T ? value : null;
}

class Place {
  const Place(this.name, this.country, this.lat, this.lon);
  final String name, country;
  final double lat, lon;

  static const kampala = Place('Kampala', 'Uganda', 0.3476, 32.5825);

  String get label => country.isEmpty ? name : '$name, $country';
}

class Hourly {
  const Hourly(this.time, this.temp, this.code, this.rain);
  final DateTime time;
  final double temp;
  final int code, rain;
}

class Daily {
  const Daily(this.date, this.max, this.min, this.code, this.rain);
  final DateTime date;
  final double max, min;
  final int code, rain;
}

class Weather {
  const Weather({
    required this.city,
    required this.temp,
    required this.feels,
    required this.wind,
    required this.humidity,
    required this.code,
    required this.rain,
    required this.isDay,
    required this.hourly,
    required this.daily,
  });

  final String city;
  final double temp, feels, wind; // °C, km/h
  final int humidity, code, rain;
  final bool isDay;
  final List<Hourly> hourly;
  final List<Daily> daily;

  factory Weather.fromJson(Map<String, dynamic> j, String city) {
    final c = _requiredMap<Map<String, dynamic>>(j, 'current');
    final h = _requiredMap<Map<String, dynamic>>(j, 'hourly');
    final d = _requiredMap<Map<String, dynamic>>(j, 'daily');
    if (c == null || h == null || d == null) {
      throw const FormatException('The weather response is incomplete.');
    }
    final timeValue = c['time'];
    final now = timeValue is String
        ? DateTime.tryParse(timeValue) ?? DateTime.now()
        : DateTime.now();
    final start = DateTime(now.year, now.month, now.day, now.hour);

    final timeData = h['time'];
    final times = timeData is List ? timeData : const <dynamic>[];
    final hourly = <Hourly>[];
    for (var i = 0; i < times.length && hourly.length < 24; i++) {
      final time = times[i];
      if (time is! String) continue;
      final parsed = DateTime.tryParse(time);
      if (parsed == null) continue;
      final t = parsed;
      if (t.isBefore(start)) continue;
      hourly.add(Hourly(
        t,
        _n(_at(h['temperature_2m'], i)),
        _i(_at(h['weather_code'], i)),
        _i(_at(h['precipitation_probability'], i)),
      ));
    }

    final dateData = d['time'];
    final dt = dateData is List ? dateData : const <dynamic>[];
    final daily = <Daily>[];
    for (var i = 0; i < dt.length; i++) {
      final date = dt[i];
      if (date is! String) continue;
      final parsed = DateTime.tryParse(date);
      if (parsed == null) continue;
      daily.add(Daily(
        parsed,
        _n(_at(d['temperature_2m_max'], i)),
        _n(_at(d['temperature_2m_min'], i)),
        _i(_at(d['weather_code'], i)),
        _i(_at(d['precipitation_probability_max'], i)),
      ));
    }

    return Weather(
      city: city,
      temp: _n(c['temperature_2m']),
      feels: _n(c['apparent_temperature']),
      wind: _n(c['wind_speed_10m']),
      humidity: _i(c['relative_humidity_2m']),
      code: _i(c['weather_code']),
      rain: hourly.isEmpty ? 0 : hourly.first.rain,
      isDay: c['is_day'] == 1,
      hourly: hourly,
      daily: daily,
    );
  }
}

/// WMO weather code -> label + icon.
(String, IconData) describe(int code, {bool day = true}) {
  if (code == 0) {
    return day
        ? ('Clear sky', Icons.wb_sunny_rounded)
        : ('Clear night', Icons.nights_stay_rounded);
  }
  if (code <= 2) return ('Partly cloudy', Icons.wb_cloudy_rounded);
  if (code == 3) return ('Overcast', Icons.cloud_rounded);
  if (code == 45 || code == 48) return ('Foggy', Icons.foggy);
  if (code >= 51 && code <= 57) return ('Drizzle', Icons.grain_rounded);
  if (code >= 61 && code <= 67) return ('Rain', Icons.umbrella_rounded);
  if (code >= 71 && code <= 77) return ('Snow', Icons.ac_unit_rounded);
  if (code >= 80 && code <= 82) return ('Showers', Icons.umbrella_rounded);
  if (code == 85 || code == 86) return ('Snow showers', Icons.cloudy_snowing);
  if (code >= 95) return ('Thunderstorm', Icons.thunderstorm_rounded);
  return ('Cloudy', Icons.cloud_rounded);
}

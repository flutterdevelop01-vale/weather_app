import 'package:flutter/material.dart';

double _n(dynamic v) => (v as num).toDouble();
int _i(dynamic v) => (v as num?)?.toInt() ?? 0;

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
    final c = j['current'] as Map<String, dynamic>;
    final h = j['hourly'] as Map<String, dynamic>;
    final d = j['daily'] as Map<String, dynamic>;
    final now = DateTime.parse(c['time'] as String);
    final start = DateTime(now.year, now.month, now.day, now.hour);

    final times = h['time'] as List;
    final hourly = <Hourly>[];
    for (var i = 0; i < times.length && hourly.length < 24; i++) {
      final t = DateTime.parse(times[i] as String);
      if (t.isBefore(start)) continue;
      hourly.add(Hourly(
        t,
        _n(h['temperature_2m'][i]),
        _i(h['weather_code'][i]),
        _i(h['precipitation_probability'][i]),
      ));
    }

    final dt = d['time'] as List;
    final daily = [
      for (var i = 0; i < dt.length; i++)
        Daily(
          DateTime.parse(dt[i] as String),
          _n(d['temperature_2m_max'][i]),
          _n(d['temperature_2m_min'][i]),
          _i(d['weather_code'][i]),
          _i(d['precipitation_probability_max'][i]),
        ),
    ];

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

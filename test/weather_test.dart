import 'package:flutter_test/flutter_test.dart';

import 'package:weather_app/core/core.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  group('Weather.fromJson', () {
    test('parses complete forecast data', () {
      final weather = Weather.fromJson({
        'current': {
          'time': '2026-12-21T12:00',
          'temperature_2m': 24.6,
          'apparent_temperature': 25.2,
          'relative_humidity_2m': 61,
          'weather_code': 1,
          'wind_speed_10m': 12.3,
          'is_day': 1,
        },
        'hourly': {
          'time': [
            '2026-12-21T11:00',
            '2026-12-21T12:00',
            '2026-12-21T13:00',
          ],
          'temperature_2m': [23.0, 24.6, 25.1],
          'weather_code': [1, 1, 2],
          'precipitation_probability': [10, 20, 30],
        },
        'daily': {
          'time': ['2026-12-21'],
          'temperature_2m_max': [27.0],
          'temperature_2m_min': [18.0],
          'weather_code': [2],
          'precipitation_probability_max': [30],
        },
      }, 'Kampala');

      expect(weather.city, 'Kampala');
      expect(weather.temp, 24.6);
      expect(weather.hourly, hasLength(2));
      expect(weather.hourly.first.rain, 20);
      expect(weather.daily, hasLength(1));
    });

    test('rejects an incomplete response', () {
      expect(
        () => Weather.fromJson({'current': {}}, 'Kampala'),
        throwsFormatException,
      );
    });

    test('handles missing hourly and daily arrays', () {
      final weather = Weather.fromJson({
        'current': {
          'time': '2026-12-21T12:00',
          'temperature_2m': 24,
          'apparent_temperature': 25,
          'relative_humidity_2m': 60,
          'weather_code': 0,
          'wind_speed_10m': 10,
          'is_day': 1,
        },
        'hourly': {},
        'daily': {},
      }, 'Kampala');

      expect(weather.hourly, isEmpty);
      expect(weather.daily, isEmpty);
      expect(weather.rain, 0);
    });

    test('handles shorter value arrays', () {
      final weather = Weather.fromJson({
        'current': {
          'time': '2026-12-21T12:00',
          'temperature_2m': 24,
          'apparent_temperature': 25,
          'relative_humidity_2m': 60,
          'weather_code': 0,
          'wind_speed_10m': 10,
          'is_day': 1,
        },
        'hourly': {
          'time': ['2026-12-21T12:00', '2026-12-21T13:00'],
          'temperature_2m': [24],
        },
        'daily': {
          'time': ['2026-12-21'],
        },
      }, 'Kampala');

      expect(weather.hourly, hasLength(2));
      expect(weather.hourly.last.temp, 0);
      expect(weather.daily, hasLength(1));
      expect(weather.daily.first.max, 0);
    });
  });

  test('fmtTemp formats Celsius and Fahrenheit', () {
    expect(fmtTemp(20, false), '20°');
    expect(fmtTemp(20, true), '68°');
  });

  test('weather descriptions cover clear and rain codes', () {
    expect(describe(0, day: true).$1, 'Clear sky');
    expect(describe(0, day: false).$1, 'Clear night');
    expect(describe(63).$1, 'Rain');
  });
}

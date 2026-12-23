import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather.dart';

class WeatherService {
  WeatherService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 6),
              receiveTimeout: const Duration(seconds: 6),
            ));

  final Dio _dio;

  String _key(Place p) =>
      'weather_cache_${p.lat.toStringAsFixed(3)}_${p.lon.toStringAsFixed(3)}';

  Future<Weather> fetch(Place p) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': p.lat,
          'longitude': p.lon,
          'current':
              'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,is_day',
          'hourly': 'temperature_2m,weather_code,precipitation_probability',
          'daily':
              'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
          'timezone': 'auto',
          'forecast_days': 7,
        },
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(p), jsonEncode(r.data));
      return Weather.fromJson(r.data!, p.name);
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_key(p));
      if (cached != null) {
        return Weather.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
          p.name,
        );
      }
      rethrow;
    }
  }

  Future<List<Place>> search(String q) async {
    final r = await _dio.get<Map<String, dynamic>>(
      'https://geocoding-api.open-meteo.com/v1/search',
      queryParameters: {'name': q, 'count': 6, 'language': 'en'},
    );
    final list = (r.data?['results'] as List?) ?? const [];
    return [
      for (final e in list)
        Place(
          e['name'] as String,
          (e['country'] as String?) ?? '',
          (e['latitude'] as num).toDouble(),
          (e['longitude'] as num).toDouble(),
        ),
    ];
  }
}

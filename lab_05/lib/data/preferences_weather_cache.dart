import 'dart:convert';

import 'package:lab_05/data/weather_cache.dart';
import 'package:lab_05/domain/weather_reading.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesWeatherCache implements WeatherCache {
  PreferencesWeatherCache(this._preferences);

  static const _key = 'lab05.current-weather';
  final SharedPreferences _preferences;

  static Future<PreferencesWeatherCache> create() async =>
      PreferencesWeatherCache(await SharedPreferences.getInstance());

  @override
  Future<WeatherReading?> read() async {
    final value = _preferences.getString(_key);
    if (value == null) return null;
    try {
      final decoded = jsonDecode(value);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('Expected a weather record.');
      }
      return WeatherReading.fromJson(decoded);
    } on FormatException {
      throw const WeatherCacheException('Кеш погоди пошкоджений.');
    }
  }

  @override
  Future<void> write(WeatherReading reading) async {
    final saved = await _preferences.setString(
      _key,
      jsonEncode(reading.toJson()),
    );
    if (!saved) {
      throw const WeatherCacheException('Не вдалося зберегти кеш погоди.');
    }
  }
}

class WeatherCacheException implements Exception {
  const WeatherCacheException(this.message);

  final String message;

  @override
  String toString() => message;
}

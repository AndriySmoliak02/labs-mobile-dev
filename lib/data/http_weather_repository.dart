import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lab_05/data/weather_cache.dart';
import 'package:lab_05/domain/weather_reading.dart';
import 'package:lab_05/domain/weather_repository.dart';

class HttpWeatherRepository implements WeatherRepository {
  HttpWeatherRepository(this._client, this._cache);

  static final _endpoint = Uri.https(
    'api.open-meteo.com',
    '/v1/forecast',
    <String, String>{
      'latitude': '50.45',
      'longitude': '30.52',
      'current': 'temperature_2m,relative_humidity_2m,weather_code',
      'timezone': 'Europe/Kyiv',
    },
  );

  final http.Client _client;
  final WeatherCache _cache;

  @override
  Future<CachedWeather> fetchCurrent() async {
    try {
      final response = await _client
          .get(_endpoint)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw WeatherRepositoryException(
          'Сервер погоди повернув HTTP ${response.statusCode}.',
        );
      }
      final reading = _decode(response.bodyBytes);
      await _cache.write(reading);
      return CachedWeather(reading: reading, isCached: false);
    } on WeatherRepositoryException catch (error) {
      return _cachedOrThrow(error);
    } on http.ClientException {
      return _cachedOrThrow(
        const WeatherRepositoryException('Не вдалося з’єднатися із сервером.'),
      );
    } on SocketException {
      return _cachedOrThrow(
        const WeatherRepositoryException('Немає доступу до мережі.'),
      );
    } on TimeoutException {
      return _cachedOrThrow(
        const WeatherRepositoryException('Час очікування відповіді минув.'),
      );
    } on FormatException {
      return _cachedOrThrow(
        const WeatherRepositoryException('Сервер повернув некоректні дані.'),
      );
    }
  }

  WeatherReading _decode(List<int> body) {
    final decoded = jsonDecode(utf8.decode(body));
    if (decoded is! Map<String, Object?> ||
        decoded['current'] is! Map<String, Object?>) {
      throw const FormatException('Expected current weather data.');
    }
    final current = decoded['current']! as Map<String, Object?>;
    final temperature = current['temperature_2m'];
    final humidity = current['relative_humidity_2m'];
    final weatherCode = current['weather_code'];
    final observedAt = current['time'];
    if (temperature is! num ||
        humidity is! int ||
        weatherCode is! int ||
        observedAt is! String) {
      throw const FormatException('Invalid current weather data.');
    }
    return WeatherReading(
      temperature: temperature.toDouble(),
      humidity: humidity,
      weatherCode: weatherCode,
      observedAt: observedAt,
    );
  }

  Future<CachedWeather> _cachedOrThrow(WeatherRepositoryException cause) async {
    final cached = await _cache.read();
    if (cached == null) throw cause;
    return CachedWeather(reading: cached, isCached: true);
  }
}

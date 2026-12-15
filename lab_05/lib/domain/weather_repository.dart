import 'package:lab_05/domain/weather_reading.dart';

abstract interface class WeatherRepository {
  Future<CachedWeather> fetchCurrent();
}

class CachedWeather {
  const CachedWeather({required this.reading, required this.isCached});

  final WeatherReading reading;
  final bool isCached;
}

class WeatherRepositoryException implements Exception {
  const WeatherRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

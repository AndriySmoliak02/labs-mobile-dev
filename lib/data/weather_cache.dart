import 'package:lab_05/domain/weather_reading.dart';

abstract interface class WeatherCache {
  Future<WeatherReading?> read();

  Future<void> write(WeatherReading reading);
}

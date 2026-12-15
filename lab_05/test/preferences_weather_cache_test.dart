import 'package:flutter_test/flutter_test.dart';
import 'package:lab_05/data/preferences_weather_cache.dart';
import 'package:lab_05/domain/weather_reading.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('restores saved weather after cache recreation', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const reading = WeatherReading(
      temperature: 12.5,
      humidity: 72,
      weatherCode: 3,
      observedAt: '2026-06-01T12:00',
    );
    final preferences = await SharedPreferences.getInstance();
    await PreferencesWeatherCache(preferences).write(reading);

    final restored = await PreferencesWeatherCache(
      await SharedPreferences.getInstance(),
    ).read();

    expect(restored?.temperature, reading.temperature);
    expect(restored?.humidity, reading.humidity);
    expect(restored?.weatherCode, reading.weatherCode);
    expect(restored?.observedAt, reading.observedAt);
  });
}

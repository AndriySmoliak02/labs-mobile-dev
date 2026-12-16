import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab_05/data/http_weather_repository.dart';
import 'package:lab_05/data/weather_cache.dart';
import 'package:lab_05/domain/weather_reading.dart';
import 'package:lab_05/domain/weather_repository.dart';

void main() {
  test('loads current weather and writes it to offline cache', () async {
    final cache = MemoryWeatherCache();
    final repository = HttpWeatherRepository(
      MockClient((_) async => http.Response(_body, 200)),
      cache,
    );

    final result = await repository.fetchCurrent();

    expect(result.isCached, isFalse);
    expect(result.reading.temperature, 18.5);
    expect(result.reading.humidity, 62);
    expect(cache.reading, result.reading);
  });

  test('returns cached weather when the API is unavailable', () async {
    final cache = MemoryWeatherCache()..reading = _reading;
    final repository = HttpWeatherRepository(
      MockClient((_) async => http.Response('unavailable', 503)),
      cache,
    );

    final result = await repository.fetchCurrent();

    expect(result.isCached, isTrue);
    expect(result.reading, _reading);
  });

  test('reports an API error if no offline weather is available', () async {
    final repository = HttpWeatherRepository(
      MockClient((_) async => http.Response('unavailable', 503)),
      MemoryWeatherCache(),
    );

    await expectLater(
      repository.fetchCurrent(),
      throwsA(
        isA<WeatherRepositoryException>().having(
          (error) => error.message,
          'message',
          contains('HTTP 503'),
        ),
      ),
    );
  });
}

const _reading = WeatherReading(
  temperature: 18.5,
  humidity: 62,
  weatherCode: 2,
  observedAt: '2026-06-01T12:00',
);

const _body =
    '{"current":{"temperature_2m":18.5,"relative_humidity_2m":62,'
    '"weather_code":2,"time":"2026-06-01T12:00"}}';

class MemoryWeatherCache implements WeatherCache {
  WeatherReading? reading;

  @override
  Future<WeatherReading?> read() async => reading;

  @override
  Future<void> write(WeatherReading value) async => reading = value;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab_05/data/security_sensor_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'labels air quality values as external readings and caches them',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final repository = SecuritySensorRepository(
        MockClient((_) async => http.Response(_responseBody, 200)),
        preferences,
      );

      final result = await repository.fetch();

      expect(result.isCached, isFalse);
      expect(result.sensors, hasLength(5));
      expect(result.sensors[0].title, 'PM2.5 у зовнішньому повітрі');
      expect(result.sensors[0].value, '51.7');
      expect(result.sensors[1].title, 'CO у зовнішньому повітрі');
      expect(result.sensors[2].title, contains('демо'));
      expect(preferences.getString('lab5_security_sensors'), isNotNull);
    },
  );

  test('uses the last successful snapshot when API is unavailable', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'lab5_security_sensors': _cachedSensors,
    });
    final preferences = await SharedPreferences.getInstance();
    final repository = SecuritySensorRepository(
      MockClient((_) async => http.Response('unavailable', 503)),
      preferences,
    );

    final result = await repository.fetch();

    expect(result.isCached, isTrue);
    expect(result.sensors.single.value, '24.0');
  });

  test('surfaces an API error if no cached snapshot is available', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final repository = SecuritySensorRepository(
      MockClient((_) async => http.Response('unavailable', 503)),
      preferences,
    );

    await expectLater(
      repository.fetch(),
      throwsA(isA<SensorRepositoryException>()),
    );
  });
}

const _responseBody = '{"current":{"pm2_5":51.7,"carbon_monoxide":642.0}}';

const _cachedSensors =
    '[{"id":"pm25","title":"PM2.5 у зовнішньому повітрі",'
    '"location":"Київ · Open-Meteo","value":"24.0","unit":"μg/m³",'
    '"triggered":false}]';

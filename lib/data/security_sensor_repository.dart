import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lab_05/domain/security_sensor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SensorSnapshot {
  const SensorSnapshot({required this.sensors, required this.isCached});

  final List<SecuritySensor> sensors;
  final bool isCached;
}

class SensorRepositoryException implements Exception {
  const SensorRepositoryException(this.message);

  final String message;
}

class SecuritySensorRepository {
  SecuritySensorRepository(this._client, this._preferences);

  static const _cacheKey = 'lab5_security_sensors';
  final http.Client _client;
  final SharedPreferences _preferences;

  Future<SensorSnapshot> fetch() async {
    try {
      final uri = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality'
        '?latitude=50.4501&longitude=30.5234'
        '&current=carbon_monoxide,pm2_5&timezone=auto',
      );
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return await _cachedOrThrow(
          'Сервер повернув HTTP ${response.statusCode}.',
        );
      }

      final json = jsonDecode(response.body) as Map<String, Object?>;
      final current = json['current'];
      if (current is! Map<String, dynamic> ||
          current['pm2_5'] is! num ||
          current['carbon_monoxide'] is! num) {
        throw const FormatException(
          'Відповідь API не містить показників PM2.5 і CO.',
        );
      }
      final pm25 = (current['pm2_5'] as num).toDouble();
      final carbonMonoxide = (current['carbon_monoxide'] as num).toDouble();
      final sensors = <SecuritySensor>[
        SecuritySensor(
          id: 'pm25',
          title: 'PM2.5 у зовнішньому повітрі',
          location: 'Київ · Open-Meteo',
          value: pm25.toStringAsFixed(1),
          unit: 'μg/m³',
          triggered: pm25 >= 35,
        ),
        SecuritySensor(
          id: 'co',
          title: 'CO у зовнішньому повітрі',
          location: 'Київ · Open-Meteo',
          value: carbonMonoxide.toStringAsFixed(0),
          unit: 'μg/m³',
          triggered: carbonMonoxide >= 1000,
        ),
        const SecuritySensor(
          id: 'leak',
          title: 'Протікання води · демо',
          location: 'Ванна',
          value: 'Сухо',
          unit: '',
          triggered: false,
        ),
        const SecuritySensor(
          id: 'door',
          title: 'Двері · демо',
          location: 'Вхід',
          value: 'Закрито',
          unit: '',
          triggered: false,
        ),
        const SecuritySensor(
          id: 'motion',
          title: 'Рух · демо',
          location: 'Коридор',
          value: 'Спокійно',
          unit: '',
          triggered: false,
        ),
      ];
      await _preferences.setString(
        _cacheKey,
        jsonEncode(sensors.map((sensor) => sensor.toJson()).toList()),
      );
      return SensorSnapshot(sensors: sensors, isCached: false);
    } on http.ClientException {
      return await _cachedOrThrow('Не вдалося з’єднатися із сервером.');
    } on TimeoutException {
      return await _cachedOrThrow('Час очікування відповіді минув.');
    } on FormatException catch (error) {
      return await _cachedOrThrow('Некоректна відповідь API: ${error.message}');
    }
  }

  Future<SensorSnapshot> _cachedOrThrow(String cause) async {
    final cached = _preferences.getString(_cacheKey);
    if (cached == null) throw SensorRepositoryException(cause);
    try {
      final decoded = jsonDecode(cached);
      if (decoded is! List<Object?>) {
        throw const FormatException('Некоректний формат кешу.');
      }
      final sensors = decoded
          .whereType<Map>()
          .map(
            (record) => SecuritySensor.fromJson(
              record.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
      if (sensors.isEmpty) {
        throw const FormatException('Кеш датчиків порожній.');
      }
      return SensorSnapshot(sensors: sensors, isCached: true);
    } on FormatException catch (error) {
      throw SensorRepositoryException(
        'Немає доступу до API, а кеш пошкоджений: ${error.message}',
      );
    } on TypeError {
      throw const SensorRepositoryException(
        'Немає доступу до API, а формат кешу некоректний.',
      );
    }
  }

  void close() => _client.close();
}

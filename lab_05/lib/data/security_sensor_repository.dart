import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lab_05/domain/security_sensor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecuritySensorRepository {
  SecuritySensorRepository(this._client, this._preferences);

  static const _cacheKey = 'lab5_security_sensors';
  static const _liveKey = 'lab5_security_live';
  final http.Client _client;
  final SharedPreferences _preferences;

  Future<List<SecuritySensor>> fetch() async {
    try {
      final uri = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality'
        '?latitude=50.4501&longitude=30.5234'
        '&current=carbon_monoxide,pm2_5&timezone=auto',
      );
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw Exception('REST API error');

      final json = jsonDecode(response.body) as Map<String, Object?>;
      final current = json['current'] as Map<String, Object?>;
      final pm25 = (current['pm2_5'] as num).toDouble();
      final carbonMonoxide = (current['carbon_monoxide'] as num).toDouble();
      final sensors = <SecuritySensor>[
        SecuritySensor(
          id: 'smoke',
          title: 'Датчик диму',
          location: 'Кухня',
          value: pm25.toStringAsFixed(1),
          unit: 'ug/m3',
          triggered: pm25 >= 35,
        ),
        SecuritySensor(
          id: 'gas',
          title: 'Датчик газу',
          location: 'Кухня',
          value: carbonMonoxide.toStringAsFixed(0),
          unit: 'ug/m3',
          triggered: carbonMonoxide >= 1000,
        ),
        const SecuritySensor(
          id: 'leak',
          title: 'Протікання',
          location: 'Ванна',
          value: 'Сухо',
          unit: '',
          triggered: false,
        ),
        const SecuritySensor(
          id: 'door',
          title: 'Двері',
          location: 'Вхід',
          value: 'Закрито',
          unit: '',
          triggered: false,
        ),
        const SecuritySensor(
          id: 'motion',
          title: 'Рух',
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
      await _preferences.setBool(_liveKey, true);
      return sensors;
    } catch (_) {
      await _preferences.remove(_liveKey);
      final cached = _preferences.getString(_cacheKey);
      if (cached == null) return const <SecuritySensor>[];
      final records = jsonDecode(cached) as List<Object?>;
      return records
          .whereType<Map>()
          .map(
            (record) => SecuritySensor.fromJson(
              record.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList();
    }
  }
}

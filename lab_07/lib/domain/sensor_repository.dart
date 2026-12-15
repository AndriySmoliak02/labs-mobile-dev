import 'dart:convert';

import 'package:lab_07/domain/security_sensor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SensorRepository {
  SensorRepository(this._preferences);

  static const _cacheKey = 'lab6_security_sensors';
  final SharedPreferences _preferences;

  Future<List<SecuritySensor>> load() async {
    final cached = _preferences.getString(_cacheKey);
    if (cached != null) {
      final records = jsonDecode(cached) as List<Object?>;
      return records
          .whereType<Map>()
          .map(
            (record) => SecuritySensor(
              id: record['id'] as String,
              title: record['title'] as String,
              location: record['location'] as String,
              value: record['value'] as String,
              triggered: record['triggered'] as bool,
            ),
          )
          .toList();
    }
    return _defaultSensors();
  }

  Future<void> save(List<SecuritySensor> sensors) async {
    await _preferences.setString(
      _cacheKey,
      jsonEncode(
        sensors
            .map(
              (sensor) => <String, Object?>{
                'id': sensor.id,
                'title': sensor.title,
                'location': sensor.location,
                'value': sensor.value,
                'triggered': sensor.triggered,
              },
            )
            .toList(),
      ),
    );
  }

  List<SecuritySensor> _defaultSensors() => const <SecuritySensor>[
    SecuritySensor(
      id: 'smoke',
      title: 'Датчик диму',
      location: 'Кухня',
      value: 'Норма',
      triggered: false,
    ),
    SecuritySensor(
      id: 'gas',
      title: 'Датчик газу',
      location: 'Кухня',
      value: 'Норма',
      triggered: false,
    ),
    SecuritySensor(
      id: 'leak',
      title: 'Протікання',
      location: 'Ванна',
      value: 'Сухо',
      triggered: false,
    ),
    SecuritySensor(
      id: 'door',
      title: 'Двері',
      location: 'Вхід',
      value: 'Закрито',
      triggered: false,
    ),
    SecuritySensor(
      id: 'motion',
      title: 'Рух',
      location: 'Коридор',
      value: 'Спокійно',
      triggered: false,
    ),
  ];
}

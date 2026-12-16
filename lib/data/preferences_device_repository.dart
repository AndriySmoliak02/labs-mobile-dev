import 'dart:convert';

import 'package:lab_05/data/mock_devices.dart';
import 'package:lab_05/domain/device_repository.dart';
import 'package:lab_05/domain/smart_device.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesDeviceRepository implements DeviceRepository {
  PreferencesDeviceRepository(this._preferences);

  final SharedPreferences _preferences;

  static Future<PreferencesDeviceRepository> createStore() async =>
      PreferencesDeviceRepository(await SharedPreferences.getInstance());

  @override
  Future<List<SmartDevice>> getAll(String userId) async {
    final encoded = _preferences.getString(_keyFor(userId));
    if (encoded == null) {
      final initial = List<SmartDevice>.of(mockDevices);
      await _save(userId, initial);
      return List<SmartDevice>.unmodifiable(initial);
    }
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! List<Object?>) {
        throw const FormatException('Expected a device list.');
      }
      return List<SmartDevice>.unmodifiable(
        decoded.map((item) {
          if (item is! Map<String, Object?>) {
            throw const FormatException('Invalid device record.');
          }
          return SmartDevice.fromJson(item);
        }),
      );
    } on FormatException {
      throw const DeviceRepositoryException(
        'Збережені дані пристроїв пошкоджені.',
      );
    }
  }

  @override
  Future<SmartDevice> create(String userId, SmartDevice device) async {
    final devices = await getAll(userId);
    final created = device.copyWith(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
    );
    await _save(userId, <SmartDevice>[...devices, created]);
    return created;
  }

  @override
  Future<void> update(String userId, SmartDevice device) async {
    final devices = await getAll(userId);
    final index = devices.indexWhere((item) => item.id == device.id);
    if (index < 0) {
      throw const DeviceRepositoryException('Пристрій не знайдено.');
    }
    final updated = List<SmartDevice>.of(devices)..[index] = device;
    await _save(userId, updated);
  }

  @override
  Future<void> delete(String userId, String deviceId) async {
    final devices = await getAll(userId);
    final remaining = devices.where((device) => device.id != deviceId).toList();
    if (remaining.length == devices.length) {
      throw const DeviceRepositoryException('Пристрій не знайдено.');
    }
    await _save(userId, remaining);
  }

  String _keyFor(String userId) =>
      'lab05.devices.${Uri.encodeComponent(userId)}';

  Future<void> _save(String userId, List<SmartDevice> devices) async {
    final saved = await _preferences.setString(
      _keyFor(userId),
      jsonEncode(devices.map((device) => device.toJson()).toList()),
    );
    if (!saved) {
      throw const DeviceRepositoryException(
        'Не вдалося зберегти список пристроїв.',
      );
    }
  }
}

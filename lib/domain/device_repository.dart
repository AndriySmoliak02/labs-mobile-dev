import 'package:lab_05/domain/smart_device.dart';

abstract interface class DeviceRepository {
  Future<List<SmartDevice>> getAll(String userId);

  Future<SmartDevice> create(String userId, SmartDevice device);

  Future<void> update(String userId, SmartDevice device);

  Future<void> delete(String userId, String deviceId);
}

class DeviceRepositoryException implements Exception {
  const DeviceRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

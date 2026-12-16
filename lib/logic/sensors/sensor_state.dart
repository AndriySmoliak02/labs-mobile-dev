import 'package:lab_07/domain/security_sensor.dart';

enum SensorStatus { initial, loading, loaded, failure }

class SensorState {
  const SensorState({
    this.status = SensorStatus.initial,
    this.sensors = const <SecuritySensor>[],
    this.error,
  });

  final SensorStatus status;
  final List<SecuritySensor> sensors;
  final String? error;
}

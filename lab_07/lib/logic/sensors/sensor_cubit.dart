import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_07/domain/sensor_repository.dart';
import 'package:lab_07/logic/sensors/sensor_state.dart';

class SensorCubit extends Cubit<SensorState> {
  SensorCubit(this._repository) : super(const SensorState());

  final SensorRepository _repository;

  Future<void> load() async {
    emit(const SensorState(status: SensorStatus.loading));
    try {
      final sensors = await _repository.load();
      emit(SensorState(status: SensorStatus.loaded, sensors: sensors));
    } catch (error) {
      emit(SensorState(status: SensorStatus.failure, error: '$error'));
    }
  }

  Future<void> simulate(String id) async {
    final sensors = state.sensors.map((sensor) {
      if (sensor.id != id) return sensor;
      if (sensor.triggered) {
        return sensor.copyWith(
          triggered: false,
          value: _normalValue(sensor.id),
        );
      }
      return sensor.copyWith(triggered: true, value: _alarmValue(sensor.id));
    }).toList();
    await _repository.save(sensors);
    emit(SensorState(status: SensorStatus.loaded, sensors: sensors));
  }

  String _normalValue(String id) {
    return switch (id) {
      'smoke' || 'gas' => 'Норма',
      'leak' => 'Сухо',
      'door' => 'Закрито',
      'motion' => 'Спокійно',
      _ => 'Норма',
    };
  }

  String _alarmValue(String id) {
    return switch (id) {
      'smoke' => 'Дим виявлено',
      'gas' => 'Газ виявлено',
      'leak' => 'Протікання',
      'door' => 'Відчинено',
      'motion' => 'Рух виявлено',
      _ => 'Тривога',
    };
  }
}

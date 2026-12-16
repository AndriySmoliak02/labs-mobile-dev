import 'package:flutter_test/flutter_test.dart';
import 'package:lab_05/data/preferences_device_repository.dart';
import 'package:lab_05/domain/smart_device.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('persists device create, update and delete operations', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final repository = PreferencesDeviceRepository(preferences);

    final initial = await repository.getAll('person@example.com');
    expect(initial, hasLength(5));

    final added = await repository.create(
      'person@example.com',
      const SmartDevice(
        id: '',
        name: 'Зволожувач',
        room: 'Вітальня',
        description: 'Підтримує вологість повітря.',
        icon: Icons.devices_other_outlined,
        isOn: true,
        value: 'Авто',
      ),
    );
    await repository.update('person@example.com', added.copyWith(value: '60%'));

    final restored = await PreferencesDeviceRepository(
      await SharedPreferences.getInstance(),
    ).getAll('person@example.com');
    expect(restored, hasLength(6));
    expect(
      restored.singleWhere((device) => device.id == added.id).value,
      '60%',
    );

    await repository.delete('person@example.com', added.id);
    expect(await repository.getAll('person@example.com'), hasLength(5));
  });
}

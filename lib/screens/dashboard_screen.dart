import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:lab_07/data/native_flashlight_service.dart';
import 'package:lab_07/di/service_locator.dart';
import 'package:lab_07/domain/profile.dart';
import 'package:lab_07/logic/sensors/sensor_cubit.dart';
import 'package:lab_07/logic/sensors/sensor_state.dart';
import 'package:lab_07/logic/session/session_cubit.dart';
import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({required this.profile, super.key});

  final UserProfile profile;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final NativeFlashlightService _flashlight = NativeFlashlightService();
  bool _flashlightEnabled = false;
  bool _flashlightBusy = false;

  Future<void> _toggleFlashlight() async {
    if (_flashlightBusy) return;
    setState(() => _flashlightBusy = true);
    try {
      final enabled = await _flashlight.setEnabled(!_flashlightEnabled);
      if (!mounted) return;
      setState(() => _flashlightEnabled = enabled);
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Ліхтарик недоступний')),
      );
    } finally {
      if (mounted) setState(() => _flashlightBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SensorCubit>(
      create: (_) => getIt<SensorCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Моніторинг безпеки'),
          actions: <Widget>[
            IconButton(
              tooltip: _flashlightEnabled
                  ? 'Вимкнути ліхтарик'
                  : 'Увімкнути ліхтарик',
              onPressed: _flashlightBusy ? null : _toggleFlashlight,
              icon: _flashlightBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _flashlightEnabled
                          ? Icons.flashlight_off
                          : Icons.flashlight_on,
                    ),
            ),
            IconButton(
              tooltip: 'Вийти',
              onPressed: () => context.read<SessionCubit>().signOut(),
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<SensorCubit, SensorState>(
            builder: (context, state) {
              if (state.status == SensorStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.status == SensorStatus.failure) {
                return Center(child: Text(state.error ?? 'Помилка датчиків'));
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Text(
                    'Вітаємо, ${widget.profile.name}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(widget.profile.email),
                  const SizedBox(height: 16),
                  const Text(
                    'Натисніть датчик для тестової зміни стану.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  ...state.sensors.map(
                    (sensor) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        onTap: () =>
                            context.read<SensorCubit>().simulate(sensor.id),
                        leading: CircleAvatar(
                          backgroundColor:
                              (sensor.triggered ? Colors.red : Colors.green)
                                  .withValues(alpha: 0.15),
                          foregroundColor: sensor.triggered
                              ? Colors.red
                              : Colors.green,
                          child: Icon(
                            sensor.triggered
                                ? Icons.warning_amber
                                : Icons.shield_outlined,
                          ),
                        ),
                        title: Text(sensor.title),
                        subtitle: Text(sensor.location),
                        trailing: Text(
                          sensor.triggered ? 'ТРИВОГА' : sensor.value,
                          style: TextStyle(
                            color: sensor.triggered ? Colors.red : null,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

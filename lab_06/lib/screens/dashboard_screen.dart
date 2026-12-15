import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_06/di/service_locator.dart';
import 'package:lab_06/domain/profile.dart';
import 'package:lab_06/logic/sensors/sensor_cubit.dart';
import 'package:lab_06/logic/sensors/sensor_state.dart';
import 'package:lab_06/logic/session/session_cubit.dart';
import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.profile, super.key});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SensorCubit>(
      create: (_) => getIt<SensorCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Моніторинг безпеки'),
          actions: <Widget>[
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
                    'Вітаємо, ${profile.name}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(profile.email),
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

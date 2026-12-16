import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:lab_07/data/http_task_repository.dart';
import 'package:lab_07/data/preferences_profile_repository.dart';
import 'package:lab_07/data/preferences_task_cache.dart';
import 'package:lab_07/data/task_cache.dart';
import 'package:lab_07/domain/profile.dart';
import 'package:lab_07/domain/profile_repository.dart';
import 'package:lab_07/domain/sensor_repository.dart';
import 'package:lab_07/domain/task_repository.dart';
import 'package:lab_07/logic/sensors/sensor_cubit.dart';
import 'package:lab_07/logic/session/session_cubit.dart';
import 'package:lab_07/logic/tasks/task_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  final preferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(preferences);
  getIt.registerLazySingleton<http.Client>(
    http.Client.new,
    dispose: (client) => client.close(),
  );
  getIt.registerLazySingleton<TaskCache>(
    () => PreferencesTaskCache(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<ProfileRepository>(
    () => PreferencesProfileRepository(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<TaskRepository>(
    () => HttpTaskRepository(getIt<http.Client>(), getIt<TaskCache>()),
  );
  getIt.registerLazySingleton<SensorRepository>(
    () => SensorRepository(getIt<SharedPreferences>()),
  );
  getIt.registerFactory<SensorCubit>(
    () => SensorCubit(getIt<SensorRepository>()),
  );
  getIt.registerFactoryParam<SessionCubit, UserProfile?, void>(
    (profile, _) => SessionCubit(getIt<ProfileRepository>(), profile),
  );
  getIt.registerFactory<TaskCubit>(() => TaskCubit(getIt<TaskRepository>()));
}

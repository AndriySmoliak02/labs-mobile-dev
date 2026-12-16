import 'package:flutter_test/flutter_test.dart';
import 'package:lab_06/di/service_locator.dart';
import 'package:lab_06/domain/profile.dart';
import 'package:lab_06/domain/task_repository.dart';
import 'package:lab_06/logic/session/session_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('registers shared repositories and resolves cubits with DI', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await configureDependencies();

    final firstRepository = getIt<TaskRepository>();
    final secondRepository = getIt<TaskRepository>();
    final newSession = getIt<SessionCubit>(param1: null);
    final session = getIt<SessionCubit>(
      param1: const UserProfile(name: 'A', email: 'a@example.com'),
    );

    expect(identical(firstRepository, secondRepository), isTrue);
    expect(newSession.state.profile, isNull);
    expect(session.state.profile?.name, 'A');
    await newSession.close();
    await session.close();
    await getIt.reset();
  });
}

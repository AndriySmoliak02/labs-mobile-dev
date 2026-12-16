import 'package:flutter_test/flutter_test.dart';
import 'package:lab_06/data/credential_store.dart';
import 'package:lab_06/data/preferences_profile_repository.dart';
import 'package:lab_06/data/preferences_task_cache.dart';
import 'package:lab_06/domain/profile.dart';
import 'package:lab_06/domain/profile_repository.dart';
import 'package:lab_06/domain/remote_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('restores profile and task cache from local preferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final credentials = MemoryCredentialStore();
    final profileRepository = PreferencesProfileRepository(
      preferences,
      credentials,
    );
    const profile = UserProfile(name: 'Andrii', email: 'andrii@example.com');
    const task = RemoteTask(
      id: 6,
      title: 'Check the thermostat',
      completed: true,
    );

    await profileRepository.register(profile, 'password123');
    await PreferencesTaskCache(preferences).write(<RemoteTask>[task]);

    final restoredProfile = await profileRepository.currentProfile();
    final restoredTasks = await PreferencesTaskCache(preferences).read();
    expect(restoredProfile?.email, profile.email);
    expect(restoredTasks?.single.title, task.title);
    await profileRepository.clearProfile();
    expect(await profileRepository.currentProfile(), isNull);
    await profileRepository.signIn(profile.email, 'password123');
    expect((await profileRepository.currentProfile())?.email, profile.email);
    await expectLater(
      profileRepository.signIn(profile.email, 'wrongpass'),
      throwsA(isA<ProfileRepositoryException>()),
    );
  });
}

class MemoryCredentialStore implements CredentialStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

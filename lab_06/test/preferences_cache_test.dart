import 'package:flutter_test/flutter_test.dart';
import 'package:lab_06/data/preferences_profile_repository.dart';
import 'package:lab_06/data/preferences_task_cache.dart';
import 'package:lab_06/domain/profile.dart';
import 'package:lab_06/domain/remote_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('restores profile and task cache from local preferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final profileRepository = PreferencesProfileRepository(preferences);
    const profile = UserProfile(name: 'Andrii', email: 'andrii@example.com');
    const task = RemoteTask(
      id: 6,
      title: 'Check the thermostat',
      completed: true,
    );

    await profileRepository.saveProfile(profile);
    await PreferencesTaskCache(preferences).write(<RemoteTask>[task]);

    final restoredProfile = await profileRepository.currentProfile();
    final restoredTasks = await PreferencesTaskCache(preferences).read();
    expect(restoredProfile?.email, profile.email);
    expect(restoredTasks?.single.title, task.title);
    await profileRepository.clearProfile();
    expect(await profileRepository.currentProfile(), isNull);
  });
}

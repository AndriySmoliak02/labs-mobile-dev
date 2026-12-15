import 'package:flutter_test/flutter_test.dart';
import 'package:lab_05/data/preferences_profile_repository.dart';
import 'package:lab_05/domain/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('restores a saved profile and clears the local session', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final repository = PreferencesProfileRepository(preferences);
    const profile = UserProfile(name: 'Andrii', email: 'andrii@example.com');

    await repository.saveProfile(profile);
    final restored = await repository.currentProfile();

    expect(restored?.name, profile.name);
    expect(restored?.email, profile.email);
    await repository.clearProfile();
    expect(await repository.currentProfile(), isNull);
  });
}

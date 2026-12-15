import 'package:flutter_test/flutter_test.dart';
import 'package:lab_05/data/credential_store.dart';
import 'package:lab_05/data/preferences_profile_repository.dart';
import 'package:lab_05/domain/profile.dart';
import 'package:lab_05/domain/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('registers, authenticates and restores a local account', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final credentials = MemoryCredentialStore();
    final repository = PreferencesProfileRepository(preferences, credentials);
    const profile = UserProfile(name: 'Andrii', email: 'andrii@example.com');

    await repository.register(profile, 'password123');
    final restored = await repository.currentProfile();

    expect(restored?.name, profile.name);
    expect(
      (await repository.signIn('ANDRII@example.com', 'password123')).email,
      profile.email,
    );
    await repository.clearProfile();
    expect(await repository.currentProfile(), isNull);
    await repository.signIn('andrii@example.com', 'password123');
    expect((await repository.currentProfile())?.email, profile.email);
  });

  test('rejects duplicate accounts and incorrect passwords', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final repository = PreferencesProfileRepository(
      preferences,
      MemoryCredentialStore(),
    );
    const profile = UserProfile(name: 'Andrii', email: 'andrii@example.com');
    await repository.register(profile, 'password123');

    await expectLater(
      repository.register(profile, 'otherpassword'),
      throwsA(isA<ProfileRepositoryException>()),
    );
    await expectLater(
      repository.signIn(profile.email, 'wrongpass'),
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

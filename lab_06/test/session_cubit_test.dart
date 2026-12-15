import 'package:flutter_test/flutter_test.dart';
import 'package:lab_06/domain/profile.dart';
import 'package:lab_06/domain/profile_repository.dart';
import 'package:lab_06/logic/session/session_cubit.dart';

void main() {
  test('signs in and out through the profile repository', () async {
    final repository = FakeProfileRepository();
    final cubit = SessionCubit(repository, null);

    await cubit.register('Andrii', 'andrii@example.com', 'password123');
    expect(cubit.state.profile?.name, 'Andrii');
    expect(repository.profile?.email, 'andrii@example.com');

    await cubit.signOut();
    expect(cubit.state.profile, isNull);
    expect(repository.profile, isNull);
    await cubit.signIn('andrii@example.com', 'password123');
    expect(cubit.state.profile?.email, 'andrii@example.com');
    await cubit.close();
  });
}

class FakeProfileRepository implements ProfileRepository {
  UserProfile? profile;
  final Map<String, String> passwords = <String, String>{};
  final Map<String, UserProfile> accounts = <String, UserProfile>{};

  @override
  Future<UserProfile?> currentProfile() async => profile;

  @override
  Future<void> register(UserProfile value, String valuePassword) async {
    profile = value;
    passwords[value.email] = valuePassword;
    accounts[value.email] = value;
  }

  @override
  Future<UserProfile> signIn(String email, String valuePassword) async {
    final account = accounts[email];
    if (account == null || passwords[email] != valuePassword) {
      throw const ProfileRepositoryException('Invalid credentials.');
    }
    profile = account;
    return account;
  }

  @override
  Future<void> clearProfile() async => profile = null;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lab_07/domain/profile.dart';
import 'package:lab_07/domain/profile_repository.dart';
import 'package:lab_07/logic/session/session_cubit.dart';

void main() {
  test('signs in and out through the profile repository', () async {
    final repository = FakeProfileRepository();
    final cubit = SessionCubit(repository, null);

    await cubit.signIn('Andrii', 'andrii@example.com');
    expect(cubit.state.profile?.name, 'Andrii');
    expect(repository.profile?.email, 'andrii@example.com');

    await cubit.signOut();
    expect(cubit.state.profile, isNull);
    expect(repository.profile, isNull);
    await cubit.close();
  });
}

class FakeProfileRepository implements ProfileRepository {
  UserProfile? profile;

  @override
  Future<UserProfile?> currentProfile() async => profile;

  @override
  Future<void> saveProfile(UserProfile value) async => profile = value;

  @override
  Future<void> clearProfile() async => profile = null;
}

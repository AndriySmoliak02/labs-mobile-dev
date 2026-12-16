import 'package:lab_06/domain/profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> currentProfile();

  Future<void> register(UserProfile profile, String password);

  Future<UserProfile> signIn(String email, String password);

  Future<void> clearProfile();
}

class ProfileRepositoryException implements Exception {
  const ProfileRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

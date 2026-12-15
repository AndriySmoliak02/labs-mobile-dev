import 'package:lab_05/domain/profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> currentProfile();

  Future<void> saveProfile(UserProfile profile);

  Future<void> clearProfile();
}

class ProfileRepositoryException implements Exception {
  const ProfileRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

import 'dart:convert';

import 'package:lab_05/domain/profile.dart';
import 'package:lab_05/domain/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesProfileRepository implements ProfileRepository {
  PreferencesProfileRepository(this._preferences);

  static const _key = 'lab05.user-profile';
  final SharedPreferences _preferences;

  static Future<PreferencesProfileRepository> create() async =>
      PreferencesProfileRepository(await SharedPreferences.getInstance());

  @override
  Future<UserProfile?> currentProfile() async {
    final value = _preferences.getString(_key);
    if (value == null) return null;
    try {
      final decoded = jsonDecode(value);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('Invalid profile data.');
      }
      return UserProfile.fromJson(decoded);
    } on FormatException {
      throw const ProfileRepositoryException(
        'Збережений профіль пошкоджений. Очистіть дані застосунку.',
      );
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    final saved = await _preferences.setString(
      _key,
      jsonEncode(profile.toJson()),
    );
    if (!saved) {
      throw const ProfileRepositoryException('Не вдалося зберегти профіль.');
    }
  }

  @override
  Future<void> clearProfile() async {
    final removed = await _preferences.remove(_key);
    if (!removed && _preferences.containsKey(_key)) {
      throw const ProfileRepositoryException('Не вдалося завершити сесію.');
    }
  }
}

import 'dart:convert';

import 'package:lab_05/data/credential_store.dart';
import 'package:lab_05/domain/profile.dart';
import 'package:lab_05/domain/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesProfileRepository implements ProfileRepository {
  PreferencesProfileRepository(this._preferences, this._credentials);

  static const _sessionKey = 'lab05.user-profile';
  static const _accountsKey = 'lab05.user-accounts';
  final SharedPreferences _preferences;
  final CredentialStore _credentials;

  @override
  Future<UserProfile?> currentProfile() async {
    final value = _preferences.getString(_sessionKey);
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
  Future<void> register(UserProfile profile, String password) async {
    final email = _normalizeEmail(profile.email);
    final accounts = _readAccounts();
    if (accounts.containsKey(email)) {
      throw const ProfileRepositoryException(
        'Акаунт із цією електронною поштою вже існує. Увійдіть.',
      );
    }
    final normalizedProfile = UserProfile(
      name: profile.name.trim(),
      email: email,
    );
    final credentialKey = _credentialKey(email);
    await _credentials.write(credentialKey, password);
    accounts[email] = normalizedProfile.toJson();
    try {
      await _saveAccounts(accounts);
      await _saveSession(normalizedProfile);
    } catch (_) {
      await _credentials.delete(credentialKey);
      rethrow;
    }
  }

  @override
  Future<UserProfile> signIn(String email, String password) async {
    final normalizedEmail = _normalizeEmail(email);
    final account = _readAccounts()[normalizedEmail];
    if (account == null) {
      throw const ProfileRepositoryException(
        'Акаунт не знайдено. Створіть новий акаунт.',
      );
    }
    final savedPassword = await _credentials.read(
      _credentialKey(normalizedEmail),
    );
    if (savedPassword == null || savedPassword != password) {
      throw const ProfileRepositoryException('Неправильний пароль.');
    }
    final profile = UserProfile.fromJson(account);
    await _saveSession(profile);
    return profile;
  }

  @override
  Future<void> clearProfile() async {
    final removed = await _preferences.remove(_sessionKey);
    if (!removed && _preferences.containsKey(_sessionKey)) {
      throw const ProfileRepositoryException('Не вдалося завершити сесію.');
    }
  }

  Map<String, Map<String, Object?>> _readAccounts() {
    final value = _preferences.getString(_accountsKey);
    if (value == null) return <String, Map<String, Object?>>{};
    try {
      final decoded = jsonDecode(value);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('Invalid accounts data.');
      }
      return decoded.map((email, profile) {
        if (profile is! Map<String, Object?>) {
          throw const FormatException('Invalid account profile.');
        }
        return MapEntry(email, profile);
      });
    } on FormatException {
      throw const ProfileRepositoryException(
        'Список акаунтів пошкоджений. Очистіть дані застосунку.',
      );
    }
  }

  Future<void> _saveAccounts(Map<String, Map<String, Object?>> accounts) async {
    final saved = await _preferences.setString(
      _accountsKey,
      jsonEncode(accounts),
    );
    if (!saved) {
      throw const ProfileRepositoryException('Не вдалося зберегти акаунт.');
    }
  }

  Future<void> _saveSession(UserProfile profile) async {
    final saved = await _preferences.setString(
      _sessionKey,
      jsonEncode(profile.toJson()),
    );
    if (!saved) {
      throw const ProfileRepositoryException('Не вдалося зберегти сесію.');
    }
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _credentialKey(String email) => 'lab05.password.$email';
}

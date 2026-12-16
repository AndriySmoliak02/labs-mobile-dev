import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lab_05/app.dart';
import 'package:lab_05/data/credential_store.dart';
import 'package:lab_05/data/preferences_profile_repository.dart';
import 'package:lab_05/domain/profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final profileRepository = PreferencesProfileRepository(
    preferences,
    const SecureCredentialStore(FlutterSecureStorage()),
  );
  runApp(
    LabFiveApp(
      profileRepository: profileRepository,
      initialProfile:
          await profileRepository.currentProfile() ??
          const UserProfile(name: 'Гість', email: 'guest@home.local'),
    ),
  );
}

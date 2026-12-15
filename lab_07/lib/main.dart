import 'package:lab_07/app.dart';
import 'package:lab_07/di/service_locator.dart';
import 'package:lab_07/domain/profile_repository.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  final profile = await getIt<ProfileRepository>().currentProfile();
  runApp(LabSevenApp(initialProfile: profile));
}

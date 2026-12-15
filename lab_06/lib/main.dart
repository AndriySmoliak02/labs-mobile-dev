import 'package:lab_06/app.dart';
import 'package:lab_06/di/service_locator.dart';
import 'package:lab_06/domain/profile_repository.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  final profile = await getIt<ProfileRepository>().currentProfile();
  runApp(LabSixApp(initialProfile: profile));
}

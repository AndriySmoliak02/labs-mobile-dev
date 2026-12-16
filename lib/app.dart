import 'package:lab_05/domain/profile.dart';
import 'package:lab_05/domain/profile_repository.dart';
import 'package:lab_05/screens/dashboard_screen.dart';
import 'package:lab_05/screens/login_screen.dart';
import 'package:lab_05/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class LabFiveApp extends StatefulWidget {
  const LabFiveApp({
    required this.profileRepository,
    required this.initialProfile,
    super.key,
  });

  final ProfileRepository profileRepository;
  final UserProfile? initialProfile;

  @override
  State<LabFiveApp> createState() => _LabFiveAppState();
}

class _LabFiveAppState extends State<LabFiveApp> {
  late UserProfile? _profile = widget.initialProfile;

  Future<void> _register(UserProfile profile, String password) async {
    await widget.profileRepository.register(profile, password);
    if (mounted) setState(() => _profile = profile);
  }

  Future<void> _signIn(String email, String password) async {
    final profile = await widget.profileRepository.signIn(email, password);
    if (mounted) setState(() => _profile = profile);
  }

  Future<void> _signOut() async {
    await widget.profileRepository.clearProfile();
    if (mounted) setState(() => _profile = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Домашня безпека',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: _profile == null
          ? LoginScreen(onSignIn: _signIn, onRegister: _register)
          : DashboardScreen(profile: _profile!, onLogout: _signOut),
    );
  }
}

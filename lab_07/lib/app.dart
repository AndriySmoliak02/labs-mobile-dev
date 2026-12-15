import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_07/di/service_locator.dart';
import 'package:lab_07/domain/profile.dart';
import 'package:lab_07/logic/session/session_cubit.dart';
import 'package:lab_07/screens/dashboard_screen.dart';
import 'package:lab_07/screens/login_screen.dart';
import 'package:lab_07/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class LabSevenApp extends StatelessWidget {
  const LabSevenApp({required this.initialProfile, super.key});

  final UserProfile? initialProfile;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SessionCubit>(
      create: (_) => getIt<SessionCubit>(param1: initialProfile),
      child: MaterialApp(
        title: 'Безпека дому — ЛР 7',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const _SessionRouter(),
      ),
    );
  }
}

class _SessionRouter extends StatelessWidget {
  const _SessionRouter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state.isBusy && state.profile == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.profile == null) return const LoginScreen();
        return DashboardScreen(profile: state.profile!);
      },
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_06/di/service_locator.dart';
import 'package:lab_06/domain/profile.dart';
import 'package:lab_06/logic/session/session_cubit.dart';
import 'package:lab_06/screens/dashboard_screen.dart';
import 'package:lab_06/screens/login_screen.dart';
import 'package:lab_06/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class LabSixApp extends StatelessWidget {
  const LabSixApp({required this.initialProfile, super.key});

  final UserProfile? initialProfile;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SessionCubit>(
      create: (_) => getIt<SessionCubit>(param1: initialProfile),
      child: MaterialApp(
        title: 'Безпека дому',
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

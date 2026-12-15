import 'package:lab_05/screens/dashboard_screen.dart';
import 'package:lab_05/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

class LabFiveApp extends StatelessWidget {
  const LabFiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Домашня безпека',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const DashboardScreen(),
    );
  }
}

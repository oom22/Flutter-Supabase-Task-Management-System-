import 'package:flutter/material.dart';
import 'package:task_manager_project/core/root/init_root.dart';
import 'package:task_manager_project/features/auth/screens/sign_up.dart';
import 'package:task_manager_project/features/employee/screens/emploee_dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setup();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: EmployeeDashboardScreen());
  }
}

import 'package:flutter/material.dart';
import 'constants/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/portal/home_portal_screen.dart';
import 'screens/portal/student_view_screen.dart';
import 'screens/portal/cashier_view_screen.dart';
import 'screens/portal/admin_view_screen.dart';

void main() {
  runApp(const LpuQueueApp());
}

// --- MAIN WIDGET ---
class LpuQueueApp extends StatelessWidget {
  const LpuQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LPU Queue',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const HomePortalScreen(),
        '/student': (context) => const StudentViewScreen(),
        '/cashier': (context) => const CashierViewScreen(),
        '/admin': (context) => const AdminViewScreen(),
      },
    );
  }
}
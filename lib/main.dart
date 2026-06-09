import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';
import 'services/revenue_cat_service.dart';
import 'utils/constants.dart';
import 'utils/routes.dart';

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/manager_dashboard.dart';
import 'screens/employee_dashboard.dart';
import 'screens/employees_screen.dart';
import 'screens/create_shift_screen.dart';
import 'screens/my_shifts_screen.dart';
import 'screens/time_off_screen.dart';
import 'screens/notices_screen.dart';
import 'screens/premium_screen.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Erro ao inicializar Firebase: $e');
  }

  // Inicializar RevenueCat
  await RevenueCatService.initialize();

  // Inicializar formato de datas (pt_BR)
  await initializeDateFormatting('pt_BR', null);

  runApp(const EscalaFacilApp());
}

class EscalaFacilApp extends StatelessWidget {
  const EscalaFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => const SplashScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.managerDashboard: (context) => const ManagerDashboard(),
        AppRoutes.employeeDashboard: (context) => const EmployeeDashboard(),
        AppRoutes.employees: (context) => const EmployeesScreen(),
        AppRoutes.createShift: (context) => const CreateShiftScreen(),
        AppRoutes.myShifts: (context) => const MyShiftsScreen(),
        AppRoutes.timeOff: (context) => const TimeOffScreen(),
        AppRoutes.notices: (context) => const NoticesScreen(),
        AppRoutes.premium: (context) => const PremiumScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
      },
    );
  }
}

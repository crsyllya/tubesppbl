import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'providers/admin_provider.dart';
import 'providers/event_provider.dart';
import 'providers/user_provider.dart';
import 'providers/ticket_provider.dart';
import 'theme.dart';
import 'constans.dart';

// Auth
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';

// Admin
import 'admin/admin_shell.dart';

// Organizer
import 'organizers/organizer_shell.dart';

// Visitor
import 'visitor/visitor_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EventEastApp());
}

class EventEastApp extends StatelessWidget {
  const EventEastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
        routes: {
          AppRoutes.login:    (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.adminDashboard:  (_) => const AdminShell(),
          AppRoutes.organizerHome:   (_) => const OrganizerShell(),
          AppRoutes.visitorHome:     (_) => const VisitorShell(),
        },
      ),
    );
  }
}

// ─── Splash / Auto-login router ────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final userProv = context.read<UserProvider>();
    await userProv.tryAutoLogin();

    if (!mounted) return;
    if (!userProv.isLoggedIn) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
      return;
    }

    switch (userProv.role) {
      case AppConstants.roleAdmin:
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
        break;
      case AppConstants.roleOrganizer:
        Navigator.pushReplacementNamed(context, AppRoutes.organizerHome);
        break;
      default:
        Navigator.pushReplacementNamed(context, AppRoutes.visitorHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: AppRadius.lgBorderRadius,
              ),
              child: Text('EventEast', style: AppTextStyles.brandLogo),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
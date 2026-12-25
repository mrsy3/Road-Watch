import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'models/app_models.dart';
import 'screens/admin/admin_panel_screen.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/citizen/citizen_home_screen.dart';
import 'screens/officer/officer_dashboard_screen.dart';
import 'services/roadwatch_service.dart';
import 'widgets/loading_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: 'https://pbbmxkusmcwetgizpiqb.supabase.co',
    publishableKey: 'sb_publishable_sVfj9QpPKDY-AMR45d-YgQ_PCdSJ_CO',
  );

  runApp(const RoadWatchApp());
}

class RoadWatchApp extends StatelessWidget {
  const RoadWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoadWatch Babel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _service = RoadWatchService();
  AppUser? _profile;
  bool _checking = true;
  bool _loadingComplete = false;

  @override
  void initState() {
    super.initState();
    
    _service.testSupabaseConnection();
    _initialize();
  }

  Future<void> _initialize() async {
    // Jalankan loading screen dan check session secara bersamaan
    await Future.wait([
      _checkSession(),
      Future.delayed(const Duration(seconds: 7)), // Minimum 7 detik loading
    ]);
    
    if (mounted) {
      setState(() => _loadingComplete = true);
    }
  }

  Future<void> _checkSession() async {
    setState(() => _checking = true);
    try {
      final p = await _service.getCurrentUserProfile();
      if (mounted) setState(() => _profile = p);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _logout() async {
    await _service.logout();
    if (mounted) setState(() => _profile = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loadingComplete) {
      return const LoadingScreen();
    }

    if (_profile == null) {
      return AuthScreen(onAuthenticated: _checkSession);
    }

    switch (_profile!.role) {
      case 'admin':
        return AdminPanelScreen(user: _profile!, onLogout: _logout);
      case 'petugas':
        return OfficerDashboardScreen(user: _profile!, onLogout: _logout);
      default:
        return CitizenHomeScreen(user: _profile!, onLogout: _logout);
    }
  }
}
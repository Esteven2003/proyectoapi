import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Data Layer
import 'data/datasources/local_database.dart';
import 'data/datasources/firebase_service.dart';
import 'data/repositories/digest_repository.dart';

// Logic Layer
import 'logic/providers/settings_provider.dart';
import 'logic/providers/auth_provider.dart';
import 'logic/providers/digest_provider.dart';

// Presentation Layer
import 'presentation/theme/app_theme.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences-based local DB/settings manager
  await LocalDatabase.instance.init();

  // Create FirebaseService instance and safely attempt initialization
  final firebaseService = FirebaseService();
  await firebaseService.init();

  // Create Repository instance
  final digestRepository = DigestRepository(firebaseService);

  runApp(
    MultiProvider(
      providers: [
        // Services & Repositories
        Provider<FirebaseService>.value(value: firebaseService),
        Provider<DigestRepository>.value(value: digestRepository),
        
        // Settings Provider
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(firebaseService)..loadSettings(),
        ),

        // Authentication Provider
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(firebaseService),
        ),

        // Data Provider
        ChangeNotifierProvider<DigestProvider>(
          create: (_) => DigestProvider(digestRepository),
        ),
      ],
      child: const SmartDigestApp(),
    ),
  );
}

class SmartDigestApp extends StatelessWidget {
  const SmartDigestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nutrición Yavirac',
      theme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Enforce dark theme for premium look
      debugShowCheckedModeBanner: false,
      home: const AuthenticationWrapper(),
    );
  }
}

// Router class determining initial screen based on authentication status
class AuthenticationWrapper extends StatelessWidget {
  const AuthenticationWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    switch (authProvider.status) {
      case AuthStatus.uninitialized:
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.blur_on_rounded,
                  size: 80,
                  color: AppTheme.secondaryTeal,
                ),
                SizedBox(height: 24),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryIndigo),
                  ),
                ),
              ],
            ),
          ),
        );
      case AuthStatus.authenticated:
        return const HomeScreen();
      case AuthStatus.unauthenticated:
      default:
        return const LoginScreen();
    }
  }
}

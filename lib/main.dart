import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/database/app_database.dart';
import 'core/services/auth_service.dart';
import 'core/services/google_drive_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/security/screens/passcode_lock_screen.dart';
import 'features/security/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF090D16),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize SQLite database
  await AppDatabase.instance.database;

  // Initialize Google Drive silent sign-in
  await GoogleDriveBackupService.instance.init();

  // Initialize NotificationService & daily reminder
  await NotificationService.instance.init();

  runApp(
    const ProviderScope(
      child: WalletManagerApp(),
    ),
  );
}

class WalletManagerApp extends StatefulWidget {
  const WalletManagerApp({super.key});

  @override
  State<WalletManagerApp> createState() => _WalletManagerAppState();
}

class _WalletManagerAppState extends State<WalletManagerApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _wasPaused = false;
  bool _isLockScreenVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _wasPaused = true;
    } else if (state == AppLifecycleState.resumed && _wasPaused) {
      _wasPaused = false;
      _lockIfRequired();
    }
  }

  Future<void> _lockIfRequired() async {
    if (_isLockScreenVisible) return;

    final passcodeEnabled = await AuthService.instance.isPasscodeEnabled();
    final hasPin = await AuthService.instance.hasPin();
    final biometricEnabled = await AuthService.instance.isBiometricEnabled();
    final hasBio = await AuthService.instance.isBiometricAvailable();

    final requiresLock = (passcodeEnabled && hasPin) || (biometricEnabled && hasBio);
    if (!requiresLock) return;

    final nav = _navigatorKey.currentState;
    if (nav == null) return;

    _isLockScreenVisible = true;
    nav.push(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (ctx, _, __) => PopScope(
          canPop: false,
          child: PasscodeLockScreen(
            onUnlocked: () {
              _isLockScreenVisible = false;
              if (ctx.mounted && Navigator.of(ctx).canPop()) {
                Navigator.of(ctx).pop();
              }
            },
          ),
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Wallet Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Default to Wallet Manager Dark Theme
      home: const SplashScreen(),
    );
  }
}

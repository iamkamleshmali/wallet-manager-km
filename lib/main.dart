import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/database/app_database.dart';
import 'core/services/auth_service.dart';
import 'core/services/google_drive_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/currency_formatter.dart';
import 'features/security/screens/passcode_lock_screen.dart';
import 'features/security/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set dark Fluid Glass system UI overlay style immediately (zero flicker)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.darkBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Preload currency symbol preference before first frame
  try {
    final prefs = await SharedPreferences.getInstance();
    final savedCurrency = prefs.getString(AppConstants.prefCurrencySymbol);
    if (savedCurrency != null && savedCurrency.isNotEmpty) {
      CurrencyFormatter.defaultSymbol = savedCurrency;
    }
  } catch (_) {}

  // Initialize SQLite database (runs safe v3 migration for budgets if needed)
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
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: const SplashScreen(),
    );
  }
}

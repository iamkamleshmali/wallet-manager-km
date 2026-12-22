import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';

class PasscodeLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const PasscodeLockScreen({super.key, required this.onUnlocked});

  @override
  State<PasscodeLockScreen> createState() => _PasscodeLockScreenState();
}

class _PasscodeLockScreenState extends State<PasscodeLockScreen> {
  String _enteredPin = '';
  bool _isError = false;
  bool _canUseBiometrics = false;

  @override
  void initState() {
    super.initState();
    _initAuth();
  }

  Future<void> _initAuth() async {
    final bioEnabled = await AuthService.instance.isBiometricEnabled();
    final bioAvail = await AuthService.instance.isBiometricAvailable();
    if (mounted) {
      setState(() {
        _canUseBiometrics = bioEnabled && bioAvail;
      });
    }
    if (bioEnabled && bioAvail) {
      await _tryBiometrics();
    }
  }

  Future<void> _tryBiometrics() async {
    final success = await AuthService.instance.authenticateWithBiometrics(
      reason: 'Authenticate to open Wallet Manager',
    );
    if (success && mounted) {
      widget.onUnlocked();
    }
  }

  void _onKeyPress(String key) async {
    if (_enteredPin.length >= 4) return;

    setState(() {
      _isError = false;
      _enteredPin += key;
    });

    if (_enteredPin.length == 4) {
      final valid = await AuthService.instance.verifyPin(_enteredPin);
      if (valid) {
        widget.onUnlocked();
      } else {
        setState(() {
          _isError = true;
          _enteredPin = '';
        });
      }
    }
  }

  void _onDelete() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _isError = false;
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            AmbientMeshGlow(
              child: GlassCard(
                enableBlur: true,
                padding: const EdgeInsets.all(20),
                borderRadius: 40,
                child: const Icon(
                  Icons.lock_rounded,
                  color: AppColors.accentSky,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Enter Passcode',
              style: TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _isError ? 'Incorrect passcode. Try again.' : 'Wallet Manager is locked',
              style: TextStyle(
                color: _isError ? AppColors.expense : AppColors.textSecondaryDark,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 28),

            // Glowing Frosted Glass Dot Indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final isFilled = index < _enteredPin.length;
                final dotColor = _isError ? AppColors.expense : AppColors.accentSky;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled ? dotColor : Colors.white.withOpacity(0.06),
                    border: Border.all(
                      color: isFilled ? dotColor : Colors.white.withOpacity(0.18),
                      width: 1.5,
                    ),
                    boxShadow: isFilled
                        ? [
                            BoxShadow(
                              color: dotColor.withOpacity(0.45),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                );
              }),
            ),
            const Spacer(),

            // Circular Translucent Glass Number Keys
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                children: [
                  _buildKeypadRow(['1', '2', '3']),
                  const SizedBox(height: 16),
                  _buildKeypadRow(['4', '5', '6']),
                  const SizedBox(height: 16),
                  _buildKeypadRow(['7', '8', '9']),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _canUseBiometrics
                          ? Material(
                              color: AppColors.netWorth.withOpacity(0.14),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _tryBiometrics,
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.netWorth.withOpacity(0.35)),
                                  ),
                                  child: const Icon(
                                    Icons.fingerprint_rounded,
                                    size: 32,
                                    color: AppColors.netWorth,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(width: 72, height: 72),
                      _buildKeyButton('0'),
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _onDelete,
                          child: const SizedBox(
                            width: 72,
                            height: 72,
                            child: Icon(
                              Icons.backspace_outlined,
                              size: 26,
                              color: AppColors.textSecondaryDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypadRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: keys.map((k) => _buildKeyButton(k)).toList(),
    );
  }

  Widget _buildKeyButton(String key) {
    return Material(
      color: Colors.white.withOpacity(0.06),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: () => _onKeyPress(key),
        customBorder: const CircleBorder(),
        splashColor: AppColors.accentSky.withOpacity(0.20),
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.12), width: 1),
          ),
          alignment: Alignment.center,
          child: Text(
            key,
            style: const TextStyle(
              color: AppColors.textPrimaryDark,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

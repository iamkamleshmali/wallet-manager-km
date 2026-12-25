import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _isPasscodeEnabled = false;
  bool _isBiometricEnabled = false;
  bool _hasBiometrics = false;
  final TextEditingController _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final pass = await AuthService.instance.isPasscodeEnabled();
    final bio = await AuthService.instance.isBiometricEnabled();
    final avail = await AuthService.instance.isBiometricAvailable();

    if (mounted) {
      setState(() {
        _isPasscodeEnabled = pass;
        _isBiometricEnabled = bio;
        _hasBiometrics = avail;
      });
    }
  }

  Future<bool> _verifyBeforeDisable() async {
    final bioEnabled = await AuthService.instance.isBiometricEnabled();
    final bioAvail = await AuthService.instance.isBiometricAvailable();
    if (bioEnabled && bioAvail) {
      final bioSuccess = await AuthService.instance.authenticateWithBiometrics(
        reason: 'Verify identity to disable passcode lock',
      );
      if (bioSuccess) return true;
    }

    if (!mounted) return false;
    final verifyController = TextEditingController();
    bool isError = false;

    final verified = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.darkCard,
          title: const Text('Verify Current Passcode'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter your 4-digit passcode to turn off lock protection.',
                style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: verifyController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                autofocus: true,
                style: const TextStyle(letterSpacing: 16, fontSize: 24, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  counterText: '',
                  errorText: isError ? 'Incorrect passcode' : null,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondaryDark)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentSky,
                foregroundColor: const Color(0xFF060911),
              ),
              onPressed: () async {
                if (verifyController.text.trim().length == 4) {
                  final ok = await AuthService.instance.verifyPin(verifyController.text.trim());
                  if (ok) {
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  } else {
                    setDialogState(() {
                      isError = true;
                      verifyController.clear();
                    });
                  }
                }
              },
              child: const Text('Verify', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );

    verifyController.dispose();
    return verified == true;
  }

  void _showSetPinDialog() {
    _pinController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: const Text('Set 4-Digit Passcode'),
        content: TextField(
          controller: _pinController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          style: const TextStyle(letterSpacing: 16, fontSize: 24, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
          decoration: const InputDecoration(counterText: ''),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondaryDark)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentSky,
              foregroundColor: const Color(0xFF060911),
            ),
            onPressed: () async {
              final pin = _pinController.text.trim();
              if (pin.length == 4) {
                await AuthService.instance.savePin(pin);
                await AuthService.instance.setPasscodeEnabled(true);
                setState(() => _isPasscodeEnabled = true);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Confirm', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(title: const Text('Security & Lock')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: EdgeInsets.zero,
            borderRadius: 20,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.accentPink.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accentPink.withValues(alpha: 0.28)),
                    ),
                    child: const Icon(Icons.lock_rounded, color: AppColors.accentPink, size: 20),
                  ),
                  title: const Text('Passcode Protection', style: TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Require 4-digit PIN to open app', style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 12)),
                  value: _isPasscodeEnabled,
                  activeColor: AppColors.accentSky,
                  onChanged: (val) async {
                    if (val) {
                      _showSetPinDialog();
                    } else {
                      final verified = await _verifyBeforeDisable();
                      if (verified) {
                        await AuthService.instance.setPasscodeEnabled(false);
                        if (mounted) {
                          setState(() => _isPasscodeEnabled = false);
                        }
                      }
                    }
                  },
                ),
                if (_isPasscodeEnabled) ...[
                  const Divider(color: AppColors.darkDivider, height: 1),
                  ListTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.accentIndigo.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentIndigo.withValues(alpha: 0.28)),
                      ),
                      child: const Icon(Icons.password_rounded, color: AppColors.accentIndigo, size: 20),
                    ),
                    title: const Text('Change Passcode', style: TextStyle(color: AppColors.textPrimaryDark, fontSize: 14, fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMutedDark),
                    onTap: _showSetPinDialog,
                  ),
                ],
                const Divider(color: AppColors.darkDivider, height: 1),
                SwitchListTile(
                  secondary: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.netWorth.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.netWorth.withValues(alpha: 0.28)),
                    ),
                    child: const Icon(Icons.fingerprint_rounded, color: AppColors.netWorth, size: 20),
                  ),
                  title: const Text('Biometric Authentication', style: TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    _hasBiometrics ? 'Use Fingerprint or Face ID' : 'Biometrics not available on this device',
                    style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
                  ),
                  value: _isBiometricEnabled && _hasBiometrics,
                  activeColor: AppColors.netWorth,
                  onChanged: _hasBiometrics
                      ? (val) async {
                          if (val) {
                            final success = await AuthService.instance.authenticateWithBiometrics(
                              reason: 'Verify identity to enable biometrics',
                            );
                            if (success) {
                              await AuthService.instance.setBiometricEnabled(true);
                              setState(() => _isBiometricEnabled = true);
                            }
                          } else {
                            await AuthService.instance.setBiometricEnabled(false);
                            setState(() => _isBiometricEnabled = false);
                          }
                        }
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

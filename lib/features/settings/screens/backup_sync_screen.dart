import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/google_drive_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';
import '../../../core/utils/date_formatters.dart';
import '../../accounts/providers/account_provider.dart';
import '../../budgets/providers/budget_provider.dart';
import '../../transactions/providers/transaction_provider.dart';

class BackupSyncScreen extends ConsumerStatefulWidget {
  const BackupSyncScreen({super.key});

  @override
  ConsumerState<BackupSyncScreen> createState() => _BackupSyncScreenState();
}

class _BackupSyncScreenState extends ConsumerState<BackupSyncScreen> {
  bool _isLoading = false;
  DateTime? _lastSyncTime;
  DateTime? _remoteBackupTime;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIso = prefs.getString(AppConstants.prefLastSyncTime);
    DateTime? parsed = savedIso != null ? DateTime.tryParse(savedIso) : null;

    if (mounted) {
      setState(() => _lastSyncTime = parsed);
    }

    if (GoogleDriveBackupService.instance.currentUser != null) {
      final remote = await GoogleDriveBackupService.instance.getLastBackupTimestamp();
      if (mounted) {
        setState(() => _remoteBackupTime = remote);
      }
    }
  }

  String _formatTimestamp(DateTime? dt) {
    if (dt == null) return 'Never backed up yet';
    return '${DateFormatters.formatDateWithDay(dt.toLocal())} • ${DateFormatters.formatTime(dt.toLocal())}';
  }

  Future<void> _exportLocalBackup() async {
    setState(() => _isLoading = true);
    try {
      final dbPath = await AppDatabase.instance.getDatabasePath();
      final file = File(dbPath);
      if (await file.exists()) {
        await Share.shareXFiles(
          [XFile(dbPath)],
          subject: 'Wallet Manager Database Backup',
          text: 'Backup file generated on ${DateTime.now().toLocal()}',
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Database file not found yet.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _importLocalBackup() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.single.path == null) return;
    if (!mounted) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: const Text('Restore from Local Backup?'),
        content: const Text(
          'Importing this backup will replace current records after validating the SQLite file. Continue?',
          style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondaryDark)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore', style: TextStyle(color: Color(0xFF060911), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      final pickedFile = File(result.files.single.path!);
      await AppDatabase.instance.replaceDatabaseFileSafely(pickedFile);

      await ref.read(accountsProvider.notifier).loadAccounts();
      await ref.read(transactionsProvider.notifier).loadTransactions();
      await ref.read(budgetsProvider.notifier).loadBudgets();

      if (mounted) {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local backup restored successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to restore backup: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _syncToGoogleDrive() async {
    setState(() => _isLoading = true);
    try {
      final success = await GoogleDriveBackupService.instance.uploadBackupToDrive();
      if (mounted) {
        if (success) {
          HapticFeedback.mediumImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Google Drive backup completed!')),
          );
          await _loadStatus();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Drive backup failed. Please check internet & Google account.')),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _restoreFromGoogleDrive() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: const Text('Restore from Google Drive?'),
        content: const Text(
          'Restoring from Google Drive will replace your local ledger with the cloud backup. Continue?',
          style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondaryDark)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Restore', style: TextStyle(color: Color(0xFF060911), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      final success = await GoogleDriveBackupService.instance.restoreBackupFromDrive();
      if (success) {
        await ref.read(accountsProvider.notifier).loadAccounts();
        await ref.read(transactionsProvider.notifier).loadTransactions();
        await ref.read(budgetsProvider.notifier).loadBudgets();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Google Drive backup restored successfully!'
                  : 'No backup found or restore failed.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSignOut() async {
    await GoogleDriveBackupService.instance.signOut();
    if (mounted) {
      setState(() => _remoteBackupTime = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Disconnected from Google Drive.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = GoogleDriveBackupService.instance.currentUser;
    final effectiveLastBackup = _remoteBackupTime ?? _lastSyncTime;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(title: const Text('Backup & Sync')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Honest Manual Backup Status Card (replaces non-functional auto-sync toggle)
              AmbientMeshGlow(
                child: GlassCard(
                  enableBlur: true,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.accentSky.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.accentSky.withValues(alpha: 0.30)),
                            ),
                            child: const Icon(Icons.cloud_done_rounded, color: AppColors.accentSky, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Google Drive AppData',
                                  style: TextStyle(
                                    color: AppColors.textPrimaryDark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user != null ? user.email : 'Not connected • Manual backup',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              effectiveLastBackup != null
                                  ? Icons.check_circle_rounded
                                  : Icons.schedule_rounded,
                              size: 18,
                              color: effectiveLastBackup != null
                                  ? AppColors.income
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Last Backed Up',
                                    style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                                  ),
                                  Text(
                                    _formatTimestamp(effectiveLastBackup),
                                    style: const TextStyle(
                                      color: AppColors.textPrimaryDark,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentSky,
                                foregroundColor: const Color(0xFF060911),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              onPressed: _isLoading ? null : _syncToGoogleDrive,
                              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                              label: const Text('Backup Now', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimaryDark,
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              onPressed: _isLoading ? null : _restoreFromGoogleDrive,
                              icon: const Icon(Icons.cloud_download_rounded, size: 18),
                              label: const Text('Restore', style: TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                      if (user != null) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _isLoading ? null : _handleSignOut,
                            icon: const Icon(Icons.logout_rounded, size: 16, color: AppColors.textMutedDark),
                            label: const Text(
                              'Disconnect Account',
                              style: TextStyle(color: AppColors.textMutedDark, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'On-Device SQLite Backup',
                  style: TextStyle(
                    color: AppColors.textSecondaryDark,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              GlassCard(
                padding: EdgeInsets.zero,
                borderRadius: 20,
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.income.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.save_alt_rounded, color: AppColors.income, size: 20),
                      ),
                      title: const Text(
                        'Export Local SQLite File',
                        style: TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      subtitle: const Text(
                        'Save or share a full copy of your database',
                        style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMutedDark),
                      onTap: _isLoading ? null : _exportLocalBackup,
                    ),
                    const Divider(color: AppColors.darkDivider, height: 1),
                    ListTile(
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.accentIndigo.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.restore_rounded, color: AppColors.accentIndigo, size: 20),
                      ),
                      title: const Text(
                        'Restore Local SQLite File',
                        style: TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      subtitle: const Text(
                        'Validated safely with automatic rollback',
                        style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMutedDark),
                      onTap: _isLoading ? null : _importLocalBackup,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lock_outline_rounded, color: AppColors.textMutedDark, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Backups are manual on-demand actions using Google\'s hidden appDataFolder over HTTPS. No background jobs run without your consent.',
                        style: TextStyle(
                          color: AppColors.textSecondaryDark.withValues(alpha: 0.9),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.45),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.accentSky),
              ),
            ),
        ],
      ),
    );
  }
}

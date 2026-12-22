import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/google_drive_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';
import '../../accounts/providers/account_provider.dart';
import '../../transactions/providers/transaction_provider.dart';

class BackupSyncScreen extends ConsumerStatefulWidget {
  const BackupSyncScreen({super.key});

  @override
  ConsumerState<BackupSyncScreen> createState() => _BackupSyncScreenState();
}

class _BackupSyncScreenState extends ConsumerState<BackupSyncScreen> {
  bool _isLoading = false;
  bool _autoSyncEnabled = false;
  String _syncFrequency = 'daily';
  String? _lastSyncTime;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _autoSyncEnabled = prefs.getBool(AppConstants.prefAutoSyncEnabled) ?? false;
        _syncFrequency = prefs.getString(AppConstants.prefAutoSyncFrequency) ?? 'daily';
        _lastSyncTime = prefs.getString(AppConstants.prefLastSyncTime);
      });
    }
  }

  Future<void> _toggleAutoSync(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefAutoSyncEnabled, val);
    setState(() => _autoSyncEnabled = val);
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
        title: const Text('Restore from Backup?'),
        content: const Text(
          'Importing this backup will replace current records. Are you sure you want to proceed?',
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
            child: const Text('Restore', style: TextStyle(color: Colors.white)),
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup restored successfully!')),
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Google Drive backup sync completed!')),
          );
          _loadPreferences();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Drive sync failed. Please check internet & Google account.')),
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
        title: const Text('Restore from Cloud?'),
        content: const Text(
          'Restoring from Google Drive will replace your local transactions with the cloud backup. Do you want to proceed?',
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
            child: const Text('Restore', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      final success = await GoogleDriveBackupService.instance.restoreBackupFromDrive();
      if (mounted) {
        if (success) {
          await ref.read(accountsProvider.notifier).loadAccounts();
          await ref.read(transactionsProvider.notifier).loadTransactions();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Database restored from Google Drive!')),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No valid backup found in Drive AppData folder.')),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final googleUser = GoogleDriveBackupService.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(title: const Text('Backup & Cloud Sync')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentSky))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Google Drive Section
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.accentSky.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.accentSky.withOpacity(0.28)),
                            ),
                            child: const Icon(Icons.cloud_sync_rounded, color: AppColors.accentSky, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Google Drive AppData Sync',
                                  style: TextStyle(
                                    color: AppColors.textPrimaryDark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  googleUser != null ? googleUser.email : 'Not signed in',
                                  style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          if (googleUser == null)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentSky,
                                foregroundColor: const Color(0xFF060911),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: () async {
                                setState(() => _isLoading = true);
                                try {
                                  final user = await GoogleDriveBackupService.instance.signIn();
                                  if (user == null && mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Google Sign-In was cancelled or requires Google Cloud OAuth registration with SHA-1.',
                                        ),
                                        duration: Duration(seconds: 4),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Sign in failed: $e')),
                                    );
                                  }
                                } finally {
                                  if (mounted) setState(() => _isLoading = false);
                                }
                              },
                              child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.w700)),
                            )
                          else
                            IconButton(
                              icon: const Icon(Icons.logout_rounded, color: AppColors.expense),
                              onPressed: () async {
                                await GoogleDriveBackupService.instance.signOut();
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: AppColors.darkDivider, height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Auto-Sync Backup', style: TextStyle(color: AppColors.textPrimaryDark, fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Automatically sync database to Google Drive', style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5)),
                        value: _autoSyncEnabled,
                        activeColor: AppColors.accentSky,
                        onChanged: _toggleAutoSync,
                      ),
                      if (_autoSyncEnabled)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Frequency', style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13)),
                            DropdownButton<String>(
                              value: _syncFrequency,
                              dropdownColor: AppColors.darkCardElevated,
                              underline: const SizedBox(),
                              style: const TextStyle(color: AppColors.accentSky, fontWeight: FontWeight.w700),
                              items: const [
                                DropdownMenuItem(value: 'daily', child: Text('Daily')),
                                DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                              ],
                              onChanged: (val) async {
                                if (val != null) {
                                  final prefs = await SharedPreferences.getInstance();
                                  await prefs.setString(AppConstants.prefAutoSyncFrequency, val);
                                  setState(() => _syncFrequency = val);
                                }
                              },
                            ),
                          ],
                        ),
                      if (_lastSyncTime != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Last Synced: ${_lastSyncTime!.substring(0, 16).replaceAll("T", " ")}',
                          style: const TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: AppColors.accentSky.withOpacity(0.5)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.cloud_upload_rounded, color: AppColors.accentSky, size: 18),
                              label: const Text('Sync Now', style: TextStyle(color: AppColors.accentSky, fontWeight: FontWeight.w700)),
                              onPressed: _syncToGoogleDrive,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.white.withOpacity(0.16)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.cloud_download_rounded, color: AppColors.textSecondaryDark, size: 18),
                              label: const Text('Restore', style: TextStyle(color: AppColors.textSecondaryDark)),
                              onPressed: _restoreFromGoogleDrive,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Local SQLite Backup Section
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.accentPink.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.accentPink.withOpacity(0.28)),
                            ),
                            child: const Icon(Icons.folder_zip_rounded, color: AppColors.accentPink, size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Local SQLite Database Backup',
                                  style: TextStyle(
                                    color: AppColors.textPrimaryDark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Offline export & import of your ledger file',
                                  style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentPink,
                                foregroundColor: const Color(0xFF060911),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.download_rounded, size: 18),
                              label: const Text('Export DB', style: TextStyle(fontWeight: FontWeight.w700)),
                              onPressed: _exportLocalBackup,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.white.withOpacity(0.16)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.upload_rounded, color: AppColors.textPrimaryDark, size: 18),
                              label: const Text('Import DB', style: TextStyle(color: AppColors.textPrimaryDark)),
                              onPressed: _importLocalBackup,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

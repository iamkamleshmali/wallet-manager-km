import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/csv_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';
import '../../accounts/providers/account_provider.dart';
import '../../accounts/screens/accounts_tab_screen.dart';
import '../../transactions/providers/transaction_provider.dart';
import 'about_screen.dart';
import 'backup_sync_screen.dart';
import 'calc_box_screen.dart';
import 'configuration_screen.dart';
import 'security_settings_screen.dart';

class MoreTabScreen extends ConsumerWidget {
  const MoreTabScreen({super.key});

  void _handleCsvExportImport(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: BoxDecoration(
              color: const Color(0xEB0F172A),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.14), width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: _LeadingIconPill(icon: Icons.share_rounded, color: AppColors.income),
                    title: const Text('Export & Share CSV Ledger', style: TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Compatible with Excel and Google Sheets', style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 12)),
                    onTap: () async {
                      Navigator.pop(context);
                      await CsvService.instance.shareCsvExport();
                    },
                  ),
                  const Divider(color: AppColors.darkDivider),
                  ListTile(
                    leading: _LeadingIconPill(icon: Icons.file_upload_rounded, color: AppColors.expense),
                    title: const Text('Import Transactions from CSV', style: TextStyle(color: AppColors.textPrimaryDark, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Add transactions from a CSV file', style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 12)),
                    onTap: () async {
                      Navigator.pop(context);
                      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['csv']);
                      if (result != null && result.files.single.path != null) {
                        final content = await File(result.files.single.path!).readAsString();
                        final count = await CsvService.instance.importTransactionsFromCsv(content);
                        await ref.read(accountsProvider.notifier).loadAccounts();
                        await ref.read(transactionsProvider.notifier).loadTransactions();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Successfully imported $count transactions!')),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 18),

            const _SectionLabel('Preferences & Tools'),
            const SizedBox(height: 8),
            GlassCard(
              padding: EdgeInsets.zero,
              borderRadius: 20,
              child: Column(
                children: [
                  _GlassSettingsTile(
                    icon: Icons.tune_rounded,
                    color: AppColors.accentSky,
                    title: 'Configuration',
                    subtitle: 'INR (₹) & Daily Reminder',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConfigurationScreen())),
                  ),
                  const Divider(color: AppColors.darkDivider, height: 1),
                  _GlassSettingsTile(
                    icon: Icons.account_balance_wallet_rounded,
                    color: AppColors.accentPink,
                    title: 'Accounts & Balance Sheet',
                    subtitle: 'Manage Cash, Bank, Cards & Investments',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountsTabScreen())),
                  ),
                  const Divider(color: AppColors.darkDivider, height: 1),
                  _GlassSettingsTile(
                    icon: Icons.calculate_rounded,
                    color: const Color(0xFFFBBF24),
                    title: 'CalcBox',
                    subtitle: 'Quick Financial Calculator',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalcBoxScreen())),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const _SectionLabel('Security & Data'),
            const SizedBox(height: 8),
            GlassCard(
              padding: EdgeInsets.zero,
              borderRadius: 20,
              child: Column(
                children: [
                  _GlassSettingsTile(
                    icon: Icons.fingerprint_rounded,
                    color: AppColors.netWorth,
                    title: 'Passcode & Lock',
                    subtitle: '4-Digit PIN & Biometric Security',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SecuritySettingsScreen())),
                  ),
                  const Divider(color: AppColors.darkDivider, height: 1),
                  _GlassSettingsTile(
                    icon: Icons.cloud_sync_rounded,
                    color: AppColors.accentSky,
                    title: 'Backup & Sync',
                    subtitle: 'Google Drive AppData & Local SQLite',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BackupSyncScreen())),
                  ),
                  const Divider(color: AppColors.darkDivider, height: 1),
                  _GlassSettingsTile(
                    icon: Icons.table_chart_rounded,
                    color: AppColors.accentIndigo,
                    title: 'Excel / CSV',
                    subtitle: 'Export & Import Ledger',
                    onTap: () => _handleCsvExportImport(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const _SectionLabel('Application'),
            const SizedBox(height: 8),
            GlassCard(
              padding: EdgeInsets.zero,
              borderRadius: 20,
              child: _GlassSettingsTile(
                icon: Icons.info_outline_rounded,
                color: AppColors.accentPink,
                title: 'About App',
                subtitle: 'v${AppConstants.currentVersion} • Check for OTA Updates',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
            ),
            const SizedBox(height: 28),
            const Center(
              child: Text(
                'Wallet Manager • Double-Entry Money Manager\nOffline-First SQLite • 100% Private Ledger',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMutedDark,
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondaryDark,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _LeadingIconPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _LeadingIconPill({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.28)),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _GlassSettingsTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GlassSettingsTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _LeadingIconPill(icon: icon, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondaryDark,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMutedDark),
          ],
        ),
      ),
    );
  }
}

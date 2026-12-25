import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../accounts/screens/accounts_tab_screen.dart';
import '../settings/screens/more_tab_screen.dart';
import '../stats/screens/stats_tab_screen.dart';
import '../transactions/models/transaction_model.dart';
import '../transactions/screens/transaction_form_modal.dart';
import '../transactions/screens/transactions_tab_screen.dart';
import '../updater/services/github_update_service.dart';
import '../updater/widgets/force_update_dialog.dart';

class MainBottomNavScaffold extends ConsumerStatefulWidget {
  const MainBottomNavScaffold({super.key});

  @override
  ConsumerState<MainBottomNavScaffold> createState() => _MainBottomNavScaffoldState();
}

class _MainBottomNavScaffoldState extends ConsumerState<MainBottomNavScaffold> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  late final List<Widget> _screens = [
    const TransactionsTabScreen(),
    const StatsTabScreen(),
    const AccountsTabScreen(),
    MoreTabScreen(onOpenAccountsTab: () => _selectTab(2)),
  ];

  @override
  void initState() {
    super.initState();
    // GitHub OTA In-App update check on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkGithubReleaseUpdate();
    });
  }

  Future<void> _checkGithubReleaseUpdate() async {
    try {
      final release = await GithubUpdateService.instance.fetchLatestRelease();
      if (release != null) {
        final needsUpdate = await GithubUpdateService.instance.isUpdateAvailable(release);
        if (needsUpdate && release.apkDownloadUrl != null && mounted) {
          ForceUpdateDialog.show(context, release);
        }
      }
    } catch (_) {
      // Graceful silent error handling if offline
    }
  }

  void _showQuickAddSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: BoxDecoration(
              color: const Color(0xEB0F172A),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.14), width: 1),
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
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Quick Add Entry',
                    style: TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Record an expense, income, or account transfer',
                    style: TextStyle(
                      color: AppColors.textSecondaryDark,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAddOption(
                          icon: Icons.arrow_upward_rounded,
                          label: 'Expense',
                          color: AppColors.expense,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.pop(sheetCtx);
                            TransactionFormModal.show(
                              context,
                              initialType: TransactionType.expense,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAddOption(
                          icon: Icons.arrow_downward_rounded,
                          label: 'Income',
                          color: AppColors.income,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.pop(sheetCtx);
                            TransactionFormModal.show(
                              context,
                              initialType: TransactionType.income,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAddOption(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Transfer',
                          color: AppColors.transfer,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.pop(sheetCtx);
                            TransactionFormModal.show(
                              context,
                              initialType: TransactionType.transfer,
                            );
                          },
                        ),
                      ),
                    ],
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xCC0F172A),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _DockNavItem(
                      icon: Icons.grid_view_rounded,
                      label: 'Overview',
                      isSelected: _currentIndex == 0,
                      onTap: () => _selectTab(0),
                    ),
                    _DockNavItem(
                      icon: Icons.auto_graph_rounded,
                      label: 'Cashflow',
                      isSelected: _currentIndex == 1,
                      onTap: () => _selectTab(1),
                    ),
                    _CenterAddButton(
                      onTap: () => _showQuickAddSheet(context),
                    ),
                    _DockNavItem(
                      icon: Icons.account_balance_wallet_rounded,
                      label: 'Accounts',
                      isSelected: _currentIndex == 2,
                      onTap: () => _selectTab(2),
                    ),
                    _DockNavItem(
                      icon: Icons.tune_rounded,
                      label: 'Settings',
                      isSelected: _currentIndex == 3,
                      onTap: () => _selectTab(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DockNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.accentSky : AppColors.textSecondaryDark;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accentSky.withValues(alpha: 0.14)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 21, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CenterAddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [AppColors.accentSky, AppColors.accentIndigo],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentSky.withValues(alpha: 0.40),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Color(0xFF060911),
          size: 28,
        ),
      ),
    );
  }
}

class _QuickAddOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAddOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.32), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.20),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

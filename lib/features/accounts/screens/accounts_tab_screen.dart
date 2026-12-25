import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/currency_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/screens/transaction_form_modal.dart';
import '../models/account_model.dart';
import '../providers/account_provider.dart';
import '../widgets/account_group_card.dart';
import 'add_edit_account_dialog.dart';

class AccountsTabScreen extends ConsumerWidget {
  const AccountsTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider);
    final state = ref.watch(accountsProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        bottom: false,
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.accentSky))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
                children: [
                  // Minimal Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Accounts',
                        style: TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                        ),
                        child: Text(
                          '${state.accounts.length} wallets',
                          style: const TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Total Net Worth Frosted Glass Header Strip
                  AmbientMeshGlow(
                    child: GlassCard(
                      enableBlur: true,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Net Worth',
                            style: TextStyle(
                              color: AppColors.textSecondaryDark,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            CurrencyFormatter.format(state.netWorth, symbol: symbol),
                            style: const TextStyle(
                              color: AppColors.textPrimaryDark,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.7,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.asset.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.asset.withValues(alpha: 0.24)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.arrow_upward_rounded, size: 13, color: AppColors.asset),
                                          SizedBox(width: 4),
                                          Text(
                                            'Assets',
                                            style: TextStyle(
                                              color: AppColors.textSecondaryDark,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        CurrencyFormatter.format(state.totalAssets),
                                        style: const TextStyle(
                                          color: AppColors.asset,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.liability.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.liability.withValues(alpha: 0.24)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.arrow_downward_rounded, size: 13, color: AppColors.liability),
                                          SizedBox(width: 4),
                                          Text(
                                            'Liabilities',
                                            style: TextStyle(
                                              color: AppColors.textSecondaryDark,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        CurrencyFormatter.format(state.totalLiabilities),
                                        style: const TextStyle(
                                          color: AppColors.liability,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Floating Action Pills: Add Account & Transfer
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => AddEditAccountDialog.show(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.accentSky, AppColors.accentIndigo],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_rounded, size: 18, color: Color(0xFF060911)),
                                SizedBox(width: 6),
                                Text(
                                  'Add Account',
                                  style: TextStyle(
                                    color: Color(0xFF060911),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => TransactionFormModal.show(
                            context,
                            initialType: TransactionType.transfer,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.swap_horiz_rounded, size: 18, color: AppColors.textPrimaryDark),
                                SizedBox(width: 6),
                                Text(
                                  'Transfer',
                                  style: TextStyle(
                                    color: AppColors.textPrimaryDark,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (state.accounts.isEmpty)
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                      child: Column(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 46,
                            color: AppColors.textMutedDark.withValues(alpha: 0.7),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No wallets added yet',
                            style: TextStyle(
                              color: AppColors.textPrimaryDark,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tap Add Account above to create your Cash, Bank, or UPI wallet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondaryDark,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Layered Frosted Glass Wallet Cards by Group
                  AccountGroupCard(
                    group: AccountGroup.cash,
                    accounts: state.cashAccounts,
                    onEditAccount: (acc) => AddEditAccountDialog.show(context, accountToEdit: acc),
                    onAdjustBalance: (acc) => AdjustBalanceDialog.show(context, acc),
                  ),
                  AccountGroupCard(
                    group: AccountGroup.accounts,
                    accounts: state.bankAccounts,
                    onEditAccount: (acc) => AddEditAccountDialog.show(context, accountToEdit: acc),
                    onAdjustBalance: (acc) => AdjustBalanceDialog.show(context, acc),
                  ),
                  AccountGroupCard(
                    group: AccountGroup.cards,
                    accounts: state.cardAccounts,
                    onEditAccount: (acc) => AddEditAccountDialog.show(context, accountToEdit: acc),
                    onAdjustBalance: (acc) => AdjustBalanceDialog.show(context, acc),
                  ),
                  AccountGroupCard(
                    group: AccountGroup.investments,
                    accounts: state.investmentAccounts,
                    onEditAccount: (acc) => AddEditAccountDialog.show(context, accountToEdit: acc),
                    onAdjustBalance: (acc) => AdjustBalanceDialog.show(context, acc),
                  ),
                ],
              ),
      ),
    );
  }
}

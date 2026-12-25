import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/icon_resolver.dart';
import '../models/account_model.dart';

class AccountGroupCard extends StatefulWidget {
  final AccountGroup group;
  final List<AccountModel> accounts;
  final void Function(AccountModel account) onEditAccount;
  final void Function(AccountModel account) onAdjustBalance;

  const AccountGroupCard({
    super.key,
    required this.group,
    required this.accounts,
    required this.onEditAccount,
    required this.onAdjustBalance,
  });

  @override
  State<AccountGroupCard> createState() => _AccountGroupCardState();
}

class _AccountGroupCardState extends State<AccountGroupCard> {
  bool _isExpanded = true;

  List<Color> _groupGradient(AccountGroup group) {
    switch (group) {
      case AccountGroup.cash:
        return [const Color(0x2834D399), const Color(0x1438BDF8)];
      case AccountGroup.accounts:
        return [const Color(0x2838BDF8), const Color(0x14818CF8)];
      case AccountGroup.cards:
        return [const Color(0x28F472B6), const Color(0x14818CF8)];
      case AccountGroup.investments:
        return [const Color(0x28818CF8), const Color(0x14F472B6)];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.accounts.isEmpty) return const SizedBox();

    double groupTotal = 0.0;
    for (final acc in widget.accounts) {
      groupTotal += acc.balance;
    }

    final isLiability = widget.group.isLiability;
    final totalColor = isLiability ? AppColors.liability : AppColors.asset;
    final grad = _groupGradient(widget.group);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1),
      ),
      child: Column(
        children: [
          // Section Header
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: totalColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.group.iconData, color: totalColor, size: 17),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.group.displayName,
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CurrencyFormatter.format(groupTotal),
                    style: TextStyle(
                      color: totalColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondaryDark,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Layered Frosted Glass Wallet Cards
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                children: widget.accounts.map((acc) {
                  final accColor = Color(acc.colorValue);
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => widget.onAdjustBalance(acc),
                        onLongPress: () => widget.onEditAccount(acc),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: grad,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 1),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: accColor.withValues(alpha: 0.20),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: accColor.withValues(alpha: 0.35)),
                                ),
                                child: Icon(
                                  IconResolver.resolve(acc.iconCodePoint, fallback: IconResolver.defaultAccountIcon),
                                  color: accColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      acc.name,
                                      style: const TextStyle(
                                        color: AppColors.textPrimaryDark,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${widget.group.displayName} • Tap to adjust',
                                      style: const TextStyle(
                                        color: AppColors.textSecondaryDark,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    CurrencyFormatter.format(acc.balance),
                                    style: TextStyle(
                                      color: acc.balance < 0 ? AppColors.expense : AppColors.textPrimaryDark,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    onTap: () => widget.onEditAccount(acc),
                                    child: Text(
                                      'Edit',
                                      style: TextStyle(
                                        color: AppColors.accentSky.withValues(alpha: 0.9),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

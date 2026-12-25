import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/icon_resolver.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/transaction_model.dart';

class TransactionItemTile extends StatelessWidget {
  final TransactionModel transaction;
  final String currency;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TransactionItemTile({
    super.key,
    required this.transaction,
    this.currency = '₹',
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color amountColor;
    String sign = '';

    switch (transaction.type) {
      case TransactionType.expense:
        amountColor = AppColors.expense;
        sign = '-';
        break;
      case TransactionType.income:
        amountColor = AppColors.income;
        sign = '+';
        break;
      case TransactionType.transfer:
        amountColor = AppColors.transfer;
        sign = '';
        break;
    }

    final categoryColor = Color(transaction.categoryColorValue ?? 0xFF38BDF8);
    final iconData = transaction.categoryIconCodePoint != null
        ? IconResolver.resolve(transaction.categoryIconCodePoint)
        : (transaction.type == TransactionType.transfer
            ? Icons.swap_horiz_rounded
            : Icons.receipt_rounded);

    final badgeColor = transaction.type == TransactionType.transfer
        ? AppColors.transfer
        : categoryColor;

    final hasNote = transaction.note != null && transaction.note!.trim().isNotEmpty;
    final primaryTitle = transaction.type == TransactionType.transfer
        ? (hasNote ? transaction.note!.trim() : 'Account Transfer')
        : (hasNote ? transaction.note!.trim() : (transaction.categoryName ?? 'Uncategorized'));

    final accountLabel = transaction.type == TransactionType.transfer
        ? '${transaction.accountName ?? "Account"} → ${transaction.toAccountName ?? "Account"}'
        : (transaction.accountName ?? 'Account');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Soft Tinted Category Icon Badge
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: badgeColor.withValues(alpha: 0.28), width: 1),
              ),
              child: Icon(iconData, color: badgeColor, size: 20),
            ),
            const SizedBox(width: 12),

            // Title + Account Tag Pill
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          primaryTitle,
                          style: const TextStyle(
                            color: AppColors.textPrimaryDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (transaction.photoPath != null && transaction.photoPath!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.receipt_long_rounded,
                          size: 13,
                          color: AppColors.accentSky,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                        ),
                        child: Text(
                          accountLabel,
                          style: const TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasNote && transaction.type != TransactionType.transfer && transaction.categoryName != null) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            transaction.categoryName!,
                            style: const TextStyle(
                              color: AppColors.textMutedDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Tabular Right-Aligned Amount
            Text(
              '$sign${CurrencyFormatter.format(transaction.amount, symbol: currency)}',
              style: TextStyle(
                color: amountColor,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

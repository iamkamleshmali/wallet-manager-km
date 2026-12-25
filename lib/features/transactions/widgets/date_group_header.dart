import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatters.dart';

class DateGroupHeader extends StatelessWidget {
  final DateTime date;
  final double dayIncome;
  final double dayExpense;
  final String currency;

  const DateGroupHeader({
    super.key,
    required this.date,
    required this.dayIncome,
    required this.dayExpense,
    this.currency = '₹',
  });

  String _friendlyDateLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormatters.formatDateWithDay(d);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                _friendlyDateLabel(date),
                style: const TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  DateFormatters.formatWeekday(date),
                  style: const TextStyle(
                    color: AppColors.textSecondaryDark,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (dayIncome > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(
                    '+${CurrencyFormatter.format(dayIncome, symbol: currency)}',
                    style: const TextStyle(
                      color: AppColors.income,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              if (dayExpense > 0)
                Text(
                  '-${CurrencyFormatter.format(dayExpense, symbol: currency)}',
                  style: const TextStyle(
                    color: AppColors.expense,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

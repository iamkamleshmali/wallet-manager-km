import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/currency_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../accounts/providers/account_provider.dart';
import '../../budgets/screens/budgets_screen.dart';
import '../../transactions/models/transaction_model.dart';
import '../providers/stats_provider.dart';
import '../widgets/interactive_pie_chart.dart';
import '../widgets/net_worth_trend_chart.dart';

class StatsTabScreen extends ConsumerWidget {
  const StatsTabScreen({super.key});

  List<FlSpot> _buildCashflowSpots(StatsState state) {
    final targetType = state.statType;
    final filtered = state.periodTransactions.where((t) => t.type == targetType).toList();

    if (state.period == StatsPeriod.daily) {
      // 6 buckets of 4 hours each (0h..24h)
      final buckets = List<double>.filled(6, 0.0);
      for (final tr in filtered) {
        final idx = (tr.dateTime.hour ~/ 4).clamp(0, 5);
        buckets[idx] += tr.amount;
      }
      return List.generate(6, (i) => FlSpot(i.toDouble(), buckets[i]));
    } else if (state.period == StatsPeriod.weekly) {
      // 7 days (Mon=1 .. Sun=7)
      final buckets = List<double>.filled(7, 0.0);
      for (final tr in filtered) {
        final idx = (tr.dateTime.weekday - 1).clamp(0, 6);
        buckets[idx] += tr.amount;
      }
      return List.generate(7, (i) => FlSpot(i.toDouble(), buckets[i]));
    } else {
      // Monthly: 5 week-buckets across the month
      final buckets = List<double>.filled(5, 0.0);
      for (final tr in filtered) {
        final idx = ((tr.dateTime.day - 1) ~/ 7).clamp(0, 4);
        buckets[idx] += tr.amount;
      }
      return List.generate(5, (i) => FlSpot(i.toDouble(), buckets[i]));
    }
  }

  String _xAxisLabel(StatsPeriod period, double value) {
    final idx = value.toInt();
    if (period == StatsPeriod.daily) {
      const labels = ['12a', '4a', '8a', '12p', '4p', '8p'];
      return (idx >= 0 && idx < labels.length) ? labels[idx] : '';
    } else if (period == StatsPeriod.weekly) {
      const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return (idx >= 0 && idx < labels.length) ? labels[idx] : '';
    } else {
      return 'W${idx + 1}';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider);
    final statsState = ref.watch(statsProvider);
    final statsNotifier = ref.read(statsProvider.notifier);
    final accountsState = ref.watch(accountsProvider);
    final categoryStats = ref.watch(categoryStatsProvider);

    final isExpense = statsState.statType == TransactionType.expense;
    final totalAmount = isExpense ? statsState.totalExpense : statsState.totalIncome;
    final activeColor = isExpense ? AppColors.expense : AppColors.income;
    final activePeriod = statsState.period == StatsPeriod.yearly
        ? StatsPeriod.monthly
        : statsState.period;

    final spots = _buildCashflowSpots(statsState);
    final netCashflow = statsState.totalIncome - statsState.totalExpense;
    final txCount = statsState.periodTransactions.length;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Cashflow',
                  style: TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BudgetsScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.accentSky.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.accentSky.withValues(alpha: 0.35)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.pie_chart_rounded, size: 13, color: AppColors.accentSky),
                            SizedBox(width: 4),
                            Text(
                              'Budgets',
                              style: TextStyle(
                                color: AppColors.accentSky,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                      ),
                      child: Text(
                        '$txCount entries',
                        style: const TextStyle(
                          color: AppColors.textSecondaryDark,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Period Comparison Cards (vs previous day/week/month)
            Row(
              children: [
                Expanded(
                  child: _PeriodDeltaCard(
                    label: 'Income vs prev',
                    amount: CurrencyFormatter.format(statsState.totalIncome, symbol: symbol),
                    deltaPercent: statsState.incomeChangePercent,
                    accent: AppColors.income,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PeriodDeltaCard(
                    label: 'Expense vs prev',
                    amount: CurrencyFormatter.format(statsState.totalExpense, symbol: symbol),
                    deltaPercent: statsState.expenseChangePercent,
                    accent: AppColors.expense,
                    invertDeltaColor: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Segmented Pill Toggle: Daily | Weekly | Monthly
            GlassCard(
              padding: const EdgeInsets.all(4),
              borderRadius: 20,
              child: Row(
                children: [
                  StatsPeriod.daily,
                  StatsPeriod.weekly,
                  StatsPeriod.monthly,
                ].map((period) {
                  final selected = activePeriod == period;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => statsNotifier.setPeriod(period),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.accentSky.withValues(alpha: 0.18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: selected
                              ? Border.all(color: AppColors.accentSky.withValues(alpha: 0.45))
                              : null,
                        ),
                        child: Text(
                          period.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: selected ? AppColors.accentSky : AppColors.textSecondaryDark,
                            fontSize: 13,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Hero Spend / Cashflow Card with Curved Gradient LineChart
            AmbientMeshGlow(
              child: GlassCard(
                enableBlur: true,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isExpense ? '${activePeriod.label} Spend' : '${activePeriod.label} Income',
                          style: const TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (netCashflow >= 0 ? AppColors.netWorth : AppColors.expense)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: (netCashflow >= 0 ? AppColors.netWorth : AppColors.expense)
                                  .withValues(alpha: 0.32),
                            ),
                          ),
                          child: Text(
                            'Net ${CurrencyFormatter.format(netCashflow, showSign: true)}',
                            style: TextStyle(
                              color: netCashflow >= 0 ? AppColors.netWorth : AppColors.expense,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.format(totalAmount),
                      style: const TextStyle(
                        color: AppColors.textPrimaryDark,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Expense / Income switch pills
                    Row(
                      children: [
                        _TypePill(
                          label: 'Expense',
                          selected: isExpense,
                          color: AppColors.expense,
                          onTap: () => statsNotifier.setStatType(TransactionType.expense),
                        ),
                        const SizedBox(width: 8),
                        _TypePill(
                          label: 'Income',
                          selected: !isExpense,
                          color: AppColors.income,
                          onTap: () => statsNotifier.setStatType(TransactionType.income),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Smooth Curved fl_chart Cashflow Graph
                    SizedBox(
                      height: 150,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: Colors.white.withValues(alpha: 0.06),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 24,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      _xAxisLabel(activePeriod, value),
                                      style: const TextStyle(
                                        color: AppColors.textSecondaryDark,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          minY: 0,
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              curveSmoothness: 0.35,
                              color: activeColor,
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) =>
                                    FlDotCirclePainter(
                                  radius: 3.5,
                                  color: activeColor,
                                  strokeWidth: 1.5,
                                  strokeColor: AppColors.darkBackground,
                                ),
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    activeColor.withValues(alpha: 0.32),
                                    activeColor.withValues(alpha: 0.0),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Side-by-side Income / Expense Summary Cards
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.income.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.arrow_downward_rounded,
                                size: 16,
                                color: AppColors.income,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Income',
                              style: TextStyle(
                                color: AppColors.textSecondaryDark,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          CurrencyFormatter.format(statsState.totalIncome),
                          style: const TextStyle(
                            color: AppColors.income,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.expense.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.arrow_upward_rounded,
                                size: 16,
                                color: AppColors.expense,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Expense',
                              style: TextStyle(
                                color: AppColors.textSecondaryDark,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          CurrencyFormatter.format(statsState.totalExpense),
                          style: const TextStyle(
                            color: AppColors.expense,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Category Donut Chart
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              borderRadius: 24,
              child: InteractivePieChart(
                items: categoryStats,
                totalAmount: totalAmount,
                touchedIndex: statsState.touchedSectionIndex,
                onTouch: statsNotifier.setTouchedSectionIndex,
                centerTitle: isExpense ? 'Total Expense' : 'Total Income',
              ),
            ),
            const SizedBox(height: 14),

            // Category Breakdown List
            if (categoryStats.isNotEmpty) ...[
              GlassCard(
                padding: const EdgeInsets.all(18),
                borderRadius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Category Breakdown',
                      style: TextStyle(
                        color: AppColors.textPrimaryDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...categoryStats.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.categoryName,
                                style: const TextStyle(
                                  color: AppColors.textPrimaryDark,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${item.percentage.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: AppColors.textSecondaryDark,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              CurrencyFormatter.format(item.amount),
                              style: const TextStyle(
                                color: AppColors.textPrimaryDark,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Net Worth Trajectory
            NetWorthTrendChart(currentNetWorth: accountsState.netWorth),
          ],
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypePill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.50) : Colors.white.withValues(alpha: 0.10),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : AppColors.textSecondaryDark,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _PeriodDeltaCard extends StatelessWidget {
  final String label;
  final String amount;
  final double? deltaPercent;
  final Color accent;
  final bool invertDeltaColor;

  const _PeriodDeltaCard({
    required this.label,
    required this.amount,
    required this.deltaPercent,
    required this.accent,
    this.invertDeltaColor = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasDelta = deltaPercent != null;
    final isUp = (deltaPercent ?? 0) >= 0;
    final isGood = invertDeltaColor ? !isUp : isUp;
    final deltaColor = isGood ? AppColors.netWorth : AppColors.expenseLight;

    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMutedDark,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accent,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          if (hasDelta)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                  size: 13,
                  color: deltaColor,
                ),
                const SizedBox(width: 4),
                Text(
                  '${isUp ? '+' : ''}${deltaPercent!.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: deltaColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            )
          else
            const Text(
              'No prior data',
              style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
            ),
        ],
      ),
    );
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/currency_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/icon_resolver.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../models/budget_model.dart';
import '../providers/budget_provider.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  Future<void> _showBudgetDialog(
    BuildContext context,
    WidgetRef ref, {
    BudgetModel? existing,
  }) async {
    final categories = ref
        .read(transactionsProvider)
        .categories
        .where((c) => c.type == CategoryType.expense)
        .toList();

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No expense categories available yet.')),
      );
      return;
    }

    String selectedCategoryId = existing?.categoryId ?? categories.first.id;
    final limitController = TextEditingController(
      text: existing != null
          ? existing.monthlyLimit.toStringAsFixed(
              existing.monthlyLimit % 1 == 0 ? 0 : 2,
            )
          : '',
    );

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                decoration: BoxDecoration(
                  color: const Color(0xEB0F172A),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(
                    top: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        existing == null ? 'Set Category Budget' : 'Edit Monthly Budget',
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Category',
                        style: TextStyle(
                          color: AppColors.textSecondaryDark,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: categories.map((cat) {
                          final selected = cat.id == selectedCategoryId;
                          final color = Color(cat.colorValue);
                          return ChoiceChip(
                            avatar: Icon(
                              IconResolver.resolve(cat.iconCodePoint),
                              size: 16,
                              color: selected ? const Color(0xFF060911) : color,
                            ),
                            label: Text(
                              cat.name,
                              style: TextStyle(
                                color: selected
                                    ? const Color(0xFF060911)
                                    : AppColors.textPrimaryDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            selected: selected,
                            selectedColor: AppColors.accentSky,
                            backgroundColor: Colors.white.withValues(alpha: 0.06),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.accentSky
                                  : Colors.white.withValues(alpha: 0.12),
                            ),
                            showCheckmark: false,
                            onSelected: existing != null
                                ? null
                                : (_) {
                                    HapticFeedback.selectionClick();
                                    setModalState(() => selectedCategoryId = cat.id);
                                  },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: limitController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        autofocus: existing != null,
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        decoration: InputDecoration(
                          labelText: 'Monthly Spending Limit',
                          prefixText: '${ref.read(currencySymbolProvider)} ',
                          prefixStyle: const TextStyle(
                            color: AppColors.accentSky,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                          hintText: 'e.g. 5000',
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentSky,
                          foregroundColor: const Color(0xFF060911),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () {
                          final amount = double.tryParse(limitController.text.trim());
                          if (amount == null || amount <= 0) {
                            ScaffoldMessenger.of(sheetCtx).showSnackBar(
                              const SnackBar(content: Text('Please enter a valid positive amount.')),
                            );
                            return;
                          }
                          HapticFeedback.mediumImpact();
                          Navigator.pop(sheetCtx, true);
                        },
                        child: Text(
                          existing == null ? 'Save Budget' : 'Update Limit',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      final amount = double.tryParse(limitController.text.trim());
      if (amount != null && amount > 0) {
        await ref.read(budgetsProvider.notifier).saveBudget(
              categoryId: selectedCategoryId,
              monthlyLimit: amount,
            );
      }
    }
    limitController.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = ref.watch(currencySymbolProvider);
    final state = ref.watch(budgetsProvider);
    final notifier = ref.read(budgetsProvider.notifier);
    final monthLabel = DateFormatters.formatFullMonthYear(
      DateTime(state.year, state.month, 1),
    );

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Monthly Budgets'),
        actions: [
          IconButton(
            tooltip: 'Add Budget',
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.accentSky),
            onPressed: () => _showBudgetDialog(context, ref),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.accentSky,
        backgroundColor: AppColors.darkCard,
        onRefresh: () => notifier.loadBudgets(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // Month switcher
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              borderRadius: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, color: AppColors.textPrimaryDark),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      notifier.prevMonth();
                    },
                  ),
                  Text(
                    monthLabel,
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, color: AppColors.textPrimaryDark),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      notifier.nextMonth();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Summary card
            if (state.items.isNotEmpty) ...[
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
                          const Text(
                            'Total Budget Used',
                            style: TextStyle(
                              color: AppColors.textSecondaryDark,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (state.warningCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.warning.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                '${state.warningCount} alert${state.warningCount == 1 ? '' : 's'}',
                                style: const TextStyle(
                                  color: AppColors.warning,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${CurrencyFormatter.format(state.totalSpent, symbol: symbol)} / ${CurrencyFormatter.format(state.totalLimit, symbol: symbol)}',
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: state.overallRatio,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            state.totalSpent > state.totalLimit
                                ? AppColors.expenseLight
                                : state.overallRatio >= 0.8
                                    ? AppColors.warning
                                    : AppColors.income,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.totalRemaining >= 0
                            ? '${CurrencyFormatter.format(state.totalRemaining, symbol: symbol)} remaining this month'
                            : '${CurrencyFormatter.format(state.totalRemaining.abs(), symbol: symbol)} over overall limit',
                        style: TextStyle(
                          color: state.totalRemaining >= 0
                              ? AppColors.income
                              : AppColors.expenseLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator(color: AppColors.accentSky)),
              )
            else if (state.items.isEmpty)
              AppEmptyState(
                icon: Icons.pie_chart_outline_rounded,
                title: 'No budgets set for $monthLabel',
                message:
                    'Set monthly spending limits per category to stay on track with visual progress bars and near-limit alerts.',
                accentColor: AppColors.accentSky,
                actionLabel: 'Create First Budget',
                actionIcon: Icons.add_rounded,
                onAction: () => _showBudgetDialog(context, ref),
              )
            else
              ...state.items.map((item) => _BudgetItemCard(
                    item: item,
                    symbol: symbol,
                    onEdit: () => _showBudgetDialog(context, ref, existing: item.budget),
                    onDelete: () => notifier.deleteBudget(item.budget.id),
                  )),
          ],
        ),
      ),
    );
  }
}

class _BudgetItemCard extends StatelessWidget {
  final BudgetProgress item;
  final String symbol;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BudgetItemCard({
    required this.item,
    required this.symbol,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = item.isOverBudget
        ? AppColors.expenseLight
        : item.isNearLimit
            ? AppColors.warning
            : AppColors.income;
    final catColor = Color(item.budget.categoryColorValue ?? AppColors.accentSky.toARGB32());
    final pct = (item.ratio * 100).toStringAsFixed(0);

    return Dismissible(
      key: ValueKey(item.budget.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.expenseLight.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.expenseLight),
      ),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onEdit,
        child: GlassCard(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          borderRadius: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: catColor.withValues(alpha: 0.30)),
                    ),
                    child: Icon(
                      IconResolver.resolve(item.budget.categoryIconCodePoint),
                      color: catColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.budget.categoryName ?? 'Category',
                          style: const TextStyle(
                            color: AppColors.textPrimaryDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${CurrencyFormatter.format(item.spent, symbol: symbol)} of ${CurrencyFormatter.format(item.budget.monthlyLimit, symbol: symbol)}',
                          style: const TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 12,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.32)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.isOverBudget || item.isNearLimit) ...[
                          Icon(
                            item.isOverBudget
                                ? Icons.error_outline_rounded
                                : Icons.warning_amber_rounded,
                            size: 13,
                            color: color,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          '$pct%',
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: item.clampedRatio,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.isOverBudget
                        ? 'Over budget by ${CurrencyFormatter.format(item.remaining.abs(), symbol: symbol)}'
                        : item.isNearLimit
                            ? 'Near limit • ${CurrencyFormatter.format(item.remaining, symbol: symbol)} left'
                            : '${CurrencyFormatter.format(item.remaining, symbol: symbol)} left',
                    style: TextStyle(
                      color: item.isOverBudget || item.isNearLimit
                          ? color
                          : AppColors.textSecondaryDark,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'Tap to edit',
                    style: TextStyle(color: AppColors.textMutedDark, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/icon_resolver.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_provider.dart';

enum StatsPeriod {
  daily,
  weekly,
  monthly,
  yearly;

  String get label {
    switch (this) {
      case StatsPeriod.daily:
        return 'Daily';
      case StatsPeriod.weekly:
        return 'Weekly';
      case StatsPeriod.monthly:
        return 'Monthly';
      case StatsPeriod.yearly:
        return 'Yearly';
    }
  }
}

class CategoryStatItem {
  final String categoryId;
  final String categoryName;
  final double amount;
  final double percentage;
  final Color color;
  final IconData icon;

  const CategoryStatItem({
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.percentage,
    required this.color,
    required this.icon,
  });
}

class StatsState {
  final StatsPeriod period;
  final TransactionType statType; // expense or income
  final int touchedSectionIndex;
  final List<TransactionModel> periodTransactions;
  final List<TransactionModel> previousPeriodTransactions;
  final bool isLoading;

  const StatsState({
    this.period = StatsPeriod.monthly,
    this.statType = TransactionType.expense,
    this.touchedSectionIndex = -1,
    this.periodTransactions = const [],
    this.previousPeriodTransactions = const [],
    this.isLoading = false,
  });

  double get totalIncome => _sumByType(periodTransactions, TransactionType.income);
  double get totalExpense => _sumByType(periodTransactions, TransactionType.expense);
  double get prevTotalIncome => _sumByType(previousPeriodTransactions, TransactionType.income);
  double get prevTotalExpense => _sumByType(previousPeriodTransactions, TransactionType.expense);

  double? get incomeChangePercent => _pctChange(prevTotalIncome, totalIncome);
  double? get expenseChangePercent => _pctChange(prevTotalExpense, totalExpense);

  static double _sumByType(List<TransactionModel> list, TransactionType type) {
    double sum = 0.0;
    for (final tr in list) {
      if (tr.type == type) sum += tr.amount;
    }
    return sum;
  }

  static double? _pctChange(double previous, double current) {
    if (previous <= 0) return null;
    return ((current - previous) / previous) * 100.0;
  }

  StatsState copyWith({
    StatsPeriod? period,
    TransactionType? statType,
    int? touchedSectionIndex,
    List<TransactionModel>? periodTransactions,
    List<TransactionModel>? previousPeriodTransactions,
    bool? isLoading,
  }) {
    return StatsState(
      period: period ?? this.period,
      statType: statType ?? this.statType,
      touchedSectionIndex: touchedSectionIndex ?? this.touchedSectionIndex,
      periodTransactions: periodTransactions ?? this.periodTransactions,
      previousPeriodTransactions: previousPeriodTransactions ?? this.previousPeriodTransactions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class StatsNotifier extends StateNotifier<StatsState> {
  StatsNotifier() : super(const StatsState()) {
    loadPeriodData();
  }

  Future<void> loadPeriodData() async {
    state = state.copyWith(isLoading: true);
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;
    late DateTime prevStart;
    late DateTime prevEnd;

    switch (state.period) {
      case StatsPeriod.daily:
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        prevStart = start.subtract(const Duration(days: 1));
        prevEnd = start;
        break;
      case StatsPeriod.weekly:
        final weekday = now.weekday; // 1 = Monday, 7 = Sunday
        final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: weekday - 1));
        start = monday;
        end = monday.add(const Duration(days: 7));
        prevStart = monday.subtract(const Duration(days: 7));
        prevEnd = monday;
        break;
      case StatsPeriod.monthly:
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 1);
        prevStart = DateTime(now.year, now.month - 1, 1);
        prevEnd = start;
        break;
      case StatsPeriod.yearly:
        start = DateTime(now.year, 1, 1);
        end = DateTime(now.year + 1, 1, 1);
        prevStart = DateTime(now.year - 1, 1, 1);
        prevEnd = start;
        break;
    }

    try {
      final list = await AppDatabase.instance.getTransactionsBetween(start, end);
      final prevList = await AppDatabase.instance.getTransactionsBetween(prevStart, prevEnd);
      state = state.copyWith(
        periodTransactions: list,
        previousPeriodTransactions: prevList,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setPeriod(StatsPeriod period) {
    state = state.copyWith(period: period);
    loadPeriodData();
  }

  void setStatType(TransactionType type) {
    state = state.copyWith(statType: type, touchedSectionIndex: -1);
  }

  void setTouchedSectionIndex(int index) {
    state = state.copyWith(touchedSectionIndex: index);
  }
}

final statsProvider = StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  // Reload stats whenever transactions change
  ref.watch(transactionsProvider);
  return StatsNotifier();
});

// Computed category statistics provider using periodTransactions
final categoryStatsProvider = Provider<List<CategoryStatItem>>((ref) {
  final statsState = ref.watch(statsProvider);

  // Transfers are excluded from category expense and income
  final filtered = statsState.periodTransactions
      .where((t) => t.type == statsState.statType && t.type != TransactionType.transfer)
      .toList();
  final totalAmount = filtered.fold<double>(0.0, (acc, t) => acc + t.amount);

  if (totalAmount <= 0) return [];

  final Map<String, double> categorySums = {};
  final Map<String, String> categoryNames = {};
  final Map<String, int> categoryColors = {};
  final Map<String, int> categoryIcons = {};

  for (final tr in filtered) {
    final catId = tr.categoryId ?? 'other';
    categorySums[catId] = (categorySums[catId] ?? 0.0) + tr.amount;
    categoryNames[catId] = tr.categoryName ?? 'Other';
    categoryColors[catId] = tr.categoryColorValue ?? 0xFF8395A7;
    categoryIcons[catId] = tr.categoryIconCodePoint ?? Icons.category_rounded.codePoint;
  }

  final List<CategoryStatItem> items = [];
  categorySums.forEach((id, amount) {
    final percentage = (amount / totalAmount) * 100.0;
    items.add(
      CategoryStatItem(
        categoryId: id,
        categoryName: categoryNames[id] ?? 'Other',
        amount: amount,
        percentage: percentage,
        color: Color(categoryColors[id] ?? 0xFF8395A7),
        icon: IconResolver.resolve(categoryIcons[id]),
      ),
    );
  });

  items.sort((a, b) => b.amount.compareTo(a.amount));
  return items;
});

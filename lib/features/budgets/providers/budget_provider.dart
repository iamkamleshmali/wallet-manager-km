import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../models/budget_model.dart';

class BudgetsState {
  final int year;
  final int month;
  final List<BudgetProgress> items;
  final bool isLoading;

  const BudgetsState({
    required this.year,
    required this.month,
    this.items = const [],
    this.isLoading = false,
  });

  double get totalLimit => items.fold(0.0, (sum, i) => sum + i.budget.monthlyLimit);
  double get totalSpent => items.fold(0.0, (sum, i) => sum + i.spent);
  double get totalRemaining => totalLimit - totalSpent;
  double get overallRatio => totalLimit > 0 ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;
  int get warningCount => items.where((i) => i.isNearLimit || i.isOverBudget).length;

  BudgetsState copyWith({
    int? year,
    int? month,
    List<BudgetProgress>? items,
    bool? isLoading,
  }) {
    return BudgetsState(
      year: year ?? this.year,
      month: month ?? this.month,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class BudgetsNotifier extends StateNotifier<BudgetsState> {
  BudgetsNotifier({DateTime? initialDate})
      : super(
          BudgetsState(
            year: (initialDate ?? DateTime.now()).year,
            month: (initialDate ?? DateTime.now()).month,
          ),
        ) {
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    state = state.copyWith(isLoading: true);
    try {
      final budgets = await AppDatabase.instance.getBudgetsForMonth(state.year, state.month);
      final monthTransactions = await AppDatabase.instance.getTransactionsForMonth(state.year, state.month);

      final Map<String, double> spentByCategory = {};
      for (final tr in monthTransactions) {
        if (tr.type == TransactionType.expense && tr.categoryId != null) {
          spentByCategory[tr.categoryId!] = (spentByCategory[tr.categoryId!] ?? 0.0) + tr.amount;
        }
      }

      final items = budgets
          .map(
            (b) => BudgetProgress(
              budget: b,
              spent: spentByCategory[b.categoryId] ?? 0.0,
            ),
          )
          .toList()
        ..sort((a, b) => b.ratio.compareTo(a.ratio));

      state = state.copyWith(items: items, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setMonthYear(int year, int month) {
    state = state.copyWith(year: year, month: month);
    loadBudgets();
  }

  void prevMonth() {
    final prev = DateTime(state.year, state.month - 1, 1);
    setMonthYear(prev.year, prev.month);
  }

  void nextMonth() {
    final next = DateTime(state.year, state.month + 1, 1);
    setMonthYear(next.year, next.month);
  }

  Future<void> saveBudget({
    required String categoryId,
    required double monthlyLimit,
  }) async {
    final now = DateTime.now();
    final budget = BudgetModel(
      id: const Uuid().v4(),
      categoryId: categoryId,
      monthlyLimit: monthlyLimit,
      year: state.year,
      month: state.month,
      createdAt: now,
      updatedAt: now,
    );
    await AppDatabase.instance.upsertBudget(budget);
    await loadBudgets();
  }

  Future<void> deleteBudget(String budgetId) async {
    await AppDatabase.instance.deleteBudget(budgetId);
    await loadBudgets();
  }
}

final budgetsProvider = StateNotifierProvider<BudgetsNotifier, BudgetsState>((ref) {
  final transDate = ref.watch(transactionsProvider.select((s) => s.selectedDate));
  ref.watch(transactionsProvider.select((s) => s.transactions));
  return BudgetsNotifier(initialDate: transDate);
});

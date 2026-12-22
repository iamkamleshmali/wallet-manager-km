import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatters.dart';
import '../../accounts/providers/account_provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../widgets/date_group_header.dart';
import '../widgets/transaction_item_tile.dart';
import 'calendar_view_screen.dart';
import 'transaction_form_modal.dart';
import 'transaction_search_screen.dart';

class TransactionsTabScreen extends ConsumerStatefulWidget {
  const TransactionsTabScreen({super.key});

  @override
  ConsumerState<TransactionsTabScreen> createState() => _TransactionsTabScreenState();
}

class _TransactionsTabScreenState extends ConsumerState<TransactionsTabScreen> {
  bool _hideBalances = false;

  void _showMonthYearPicker(BuildContext context, DateTime current) {
    int selectedYear = current.year;
    int selectedMonth = current.month;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.darkCard,
              title: const Text('Select Month & Year'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () => setDialogState(() => selectedYear--),
                      ),
                      Text(
                        '$selectedYear',
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () => setDialogState(() => selectedYear++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(12, (index) {
                      final monthNum = index + 1;
                      final isSelected = selectedMonth == monthNum;
                      return ChoiceChip(
                        label: Text(
                          DateFormatters.formatMonthYear(
                            DateTime(selectedYear, monthNum, 1),
                          ).split(' ').first,
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF060911) : AppColors.textSecondaryDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.accentSky,
                        backgroundColor: AppColors.darkCardElevated,
                        onSelected: (selected) {
                          if (selected) setDialogState(() => selectedMonth = monthNum);
                        },
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondaryDark)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentSky,
                    foregroundColor: const Color(0xFF060911),
                  ),
                  onPressed: () {
                    ref.read(transactionsProvider.notifier).setMonthYear(selectedYear, selectedMonth);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Confirm', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatBalance(double amount) {
    if (_hideBalances) return '₹ ••••••';
    return CurrencyFormatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final transState = ref.watch(transactionsProvider);
    final accountsState = ref.watch(accountsProvider);
    final notifier = ref.read(transactionsProvider.notifier);

    final netWorth = accountsState.netWorth;
    final income = transState.totalIncome;
    final expense = transState.totalExpense;
    final netFlow = transState.netTotal;

    // Monthly delta vs previous net worth baseline
    final prevBaseline = netWorth - netFlow;
    double deltaPercent = 0.0;
    if (prevBaseline.abs() > 0.01) {
      deltaPercent = (netFlow / prevBaseline.abs()) * 100;
    } else if (netFlow > 0) {
      deltaPercent = 100.0;
    }
    final deltaPositive = deltaPercent >= 0;
    final deltaText = '${deltaPositive ? '+' : ''}${deltaPercent.toStringAsFixed(1)}% vs last month';

    final viewTabs = const [
      TransSubTab.daily,
      TransSubTab.calendar,
      TransSubTab.weekly,
      TransSubTab.monthly,
    ];

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Minimal Top Greeting & Controls Header
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Wallet Manager',
                          style: TextStyle(
                            color: AppColors.textPrimaryDark,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: notifier.prevMonth,
                              child: const Icon(
                                Icons.chevron_left_rounded,
                                size: 20,
                                color: AppColors.textSecondaryDark,
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => _showMonthYearPicker(context, transState.selectedDate),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      DateFormatters.formatMonthYear(transState.selectedDate),
                                      style: const TextStyle(
                                        color: AppColors.textPrimaryDark,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: AppColors.textSecondaryDark,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: notifier.nextMonth,
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: AppColors.textSecondaryDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _hideBalances ? 'Show balances' : 'Hide balances',
                    icon: Icon(
                      _hideBalances ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      size: 21,
                      color: AppColors.textSecondaryDark,
                    ),
                    onPressed: () => setState(() => _hideBalances = !_hideBalances),
                  ),
                  IconButton(
                    tooltip: 'Search transactions',
                    icon: const Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: AppColors.textSecondaryDark,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TransactionSearchScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Sub-view Switcher Pills
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                scrollDirection: Axis.horizontal,
                itemCount: viewTabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tab = viewTabs[index];
                  final isSelected = tab == transState.currentSubTab;
                  final label = tab == TransSubTab.daily ? 'Overview' : tab.label;
                  return GestureDetector(
                    onTap: () => notifier.setSubTab(tab),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentSky.withOpacity(0.16)
                            : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentSky.withOpacity(0.45)
                              : Colors.white.withOpacity(0.10),
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? AppColors.accentSky : AppColors.textSecondaryDark,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Main Content
            Expanded(
              child: _buildBody(context, transState, income, expense, netWorth, deltaText, deltaPositive),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    TransactionsState transState,
    double income,
    double expense,
    double netWorth,
    String deltaText,
    bool deltaPositive,
  ) {
    if (transState.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accentSky));
    }

    if (transState.currentSubTab == TransSubTab.calendar) {
      return const CalendarViewScreen();
    }
    if (transState.currentSubTab == TransSubTab.weekly) {
      return _buildWeeklySummary(transState);
    }
    if (transState.currentSubTab == TransSubTab.monthly) {
      return _buildMonthlySummary(transState);
    }

    final list = transState.filteredTransactions;
    final Map<String, List<TransactionModel>> grouped = {};
    for (final tr in list) {
      final dateKey = DateFormatters.formatDateIso(tr.dateTime);
      grouped.putIfAbsent(dateKey, () => []).add(tr);
    }
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
      children: [
        // Frosted My Balance Hero Card with Ambient Mesh Glow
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
                      'My Balance',
                      style: TextStyle(
                        color: AppColors.textSecondaryDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (deltaPositive ? AppColors.netWorth : AppColors.expense)
                            .withOpacity(0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (deltaPositive ? AppColors.netWorth : AppColors.expense)
                              .withOpacity(0.32),
                        ),
                      ),
                      child: Text(
                        deltaText,
                        style: TextStyle(
                          color: deltaPositive ? AppColors.netWorth : AppColors.expense,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _formatBalance(netWorth),
                  style: const TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => TransactionFormModal.show(
                          context,
                          initialType: TransactionType.expense,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.accentSky, AppColors.accentIndigo],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_rounded, size: 18, color: Color(0xFF060911)),
                              SizedBox(width: 6),
                              Text(
                                'Add Entry',
                                style: TextStyle(
                                  color: Color(0xFF060911),
                                  fontSize: 13,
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
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white.withOpacity(0.14)),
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
                                  fontSize: 13,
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Compact Income vs Expense Segmented Summary Strip
        _buildIncomeExpenseStrip(income, expense),
        const SizedBox(height: 18),

        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                color: AppColors.textPrimaryDark,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
            Text(
              '${list.length} entries',
              style: const TextStyle(
                color: AppColors.textSecondaryDark,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (list.isEmpty)
          GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 46,
                  color: AppColors.textMutedDark.withOpacity(0.7),
                ),
                const SizedBox(height: 12),
                const Text(
                  'No transactions this month',
                  style: TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap + in the dock or Add Entry above to log one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondaryDark,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          )
        else
          ...sortedKeys.map((dateKey) {
            final dayList = grouped[dateKey]!;
            final date = dayList.first.dateTime;
            double dayIncome = 0;
            double dayExpense = 0;
            for (final tr in dayList) {
              if (tr.type == TransactionType.income) dayIncome += tr.amount;
              if (tr.type == TransactionType.expense) dayExpense += tr.amount;
            }
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.zero,
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DateGroupHeader(
                    date: date,
                    dayIncome: dayIncome,
                    dayExpense: dayExpense,
                  ),
                  ...dayList.map((tr) {
                    return TransactionItemTile(
                      transaction: tr,
                      onTap: () => TransactionFormModal.show(context, transactionToEdit: tr),
                    );
                  }),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildIncomeExpenseStrip(double income, double expense) {
    final total = income + expense;
    final incomeRatio = total > 0 ? (income / total).clamp(0.05, 0.95) : 0.5;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.income,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Income',
                          style: TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatBalance(income),
                          style: const TextStyle(
                            color: AppColors.income,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withOpacity(0.10),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.expense,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Expense',
                          style: TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatBalance(expense),
                          style: const TextStyle(
                            color: AppColors.expense,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(
                    flex: (incomeRatio * 100).round(),
                    child: Container(color: AppColors.income),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: ((1 - incomeRatio) * 100).round(),
                    child: Container(color: AppColors.expense),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySummary(TransactionsState state) {
    final Map<int, List<TransactionModel>> weeks = {};
    for (final tr in state.transactions) {
      final weekNum = ((tr.dateTime.day - 1) ~/ 7) + 1;
      weeks.putIfAbsent(weekNum, () => []).add(tr);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      itemCount: 5,
      itemBuilder: (context, index) {
        final w = index + 1;
        final items = weeks[w] ?? [];
        double inc = 0;
        double exp = 0;
        for (final t in items) {
          if (t.type == TransactionType.income) inc += t.amount;
          if (t.type == TransactionType.expense) exp += t.amount;
        }
        return GlassCard(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          borderRadius: 20,
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Week $w',
                    style: const TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${items.length} transactions',
                    style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '+${_formatBalance(inc)}',
                    style: const TextStyle(
                      color: AppColors.income,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '-${_formatBalance(exp)}',
                    style: const TextStyle(
                      color: AppColors.expense,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthlySummary(TransactionsState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
      children: [
        GlassCard(
          padding: const EdgeInsets.all(20),
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormatters.formatMonthYear(state.selectedDate),
                style: const TextStyle(
                  color: AppColors.textPrimaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              _summaryRow('Total Income', _formatBalance(state.totalIncome), AppColors.income),
              const SizedBox(height: 12),
              _summaryRow('Total Expense', _formatBalance(state.totalExpense), AppColors.expense),
              const Divider(color: AppColors.darkDivider, height: 24),
              _summaryRow(
                'Net Cashflow',
                _formatBalance(state.netTotal),
                state.netTotal >= 0 ? AppColors.netWorth : AppColors.expense,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String title, String val, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 13.5)),
        Text(
          val,
          style: TextStyle(
            color: color,
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

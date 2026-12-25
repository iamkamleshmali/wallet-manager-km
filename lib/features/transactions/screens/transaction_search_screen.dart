import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../accounts/providers/account_provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_item_tile.dart';
import 'transaction_form_modal.dart';

class TransactionSearchScreen extends ConsumerStatefulWidget {
  const TransactionSearchScreen({super.key});

  @override
  ConsumerState<TransactionSearchScreen> createState() => _TransactionSearchScreenState();
}

class _TransactionSearchScreenState extends ConsumerState<TransactionSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<TransactionModel> _searchResults = [];
  bool _isSearching = false;
  String? _filterAccountId;
  String? _filterCategoryId;
  TransactionType? _filterType;
  DateTimeRange? _dateRange;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performSearch();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {});
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 220), _performSearch);
  }

  Future<void> _performSearch() async {
    setState(() => _isSearching = true);
    try {
      final results = await ref.read(transactionsProvider.notifier).searchDatabase(
            query: _searchController.text,
            accountId: _filterAccountId,
            categoryId: _filterCategoryId,
            type: _filterType,
            startDate: _dateRange?.start,
            endDate: _dateRange?.end,
          );
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _dateRange,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentSky,
            onPrimary: Color(0xFF060911),
            surface: AppColors.darkCard,
            onSurface: AppColors.textPrimaryDark,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      HapticFeedback.selectionClick();
      setState(() => _dateRange = picked);
      _performSearch();
    }
  }

  void _clearAllFilters() {
    HapticFeedback.lightImpact();
    _searchController.clear();
    setState(() {
      _filterAccountId = null;
      _filterCategoryId = null;
      _filterType = null;
      _dateRange = null;
    });
    _performSearch();
  }

  bool get _hasActiveFilters =>
      _searchController.text.isNotEmpty ||
      _filterAccountId != null ||
      _filterCategoryId != null ||
      _filterType != null ||
      _dateRange != null;

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).accounts;
    final categories = ref.watch(transactionsProvider).categories;

    final activeAccountName = _filterAccountId == null
        ? 'Account'
        : accounts
            .where((a) => a.id == _filterAccountId)
            .map((a) => a.name)
            .firstOrNull ??
            'Account';

    final activeCategoryName = _filterCategoryId == null
        ? 'Category'
        : categories
            .where((c) => c.id == _filterCategoryId)
            .map((c) => c.name)
            .firstOrNull ??
            'Category';

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search note, category, account...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor: Colors.transparent,
          ),
          style: const TextStyle(color: AppColors.textPrimaryDark, fontSize: 16),
          onChanged: _onSearchChanged,
        ),
        actions: [
          if (_hasActiveFilters)
            IconButton(
              tooltip: 'Clear Filters',
              icon: const Icon(Icons.filter_alt_off_rounded, color: AppColors.accentSky),
              onPressed: _clearAllFilters,
            ),
        ],
      ),
      body: Column(
        children: [
          // Type Filter Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              children: [
                _TypeFilterChip(
                  label: 'All',
                  selected: _filterType == null,
                  color: AppColors.accentSky,
                  onTap: () {
                    setState(() => _filterType = null);
                    _performSearch();
                  },
                ),
                const SizedBox(width: 8),
                _TypeFilterChip(
                  label: 'Expense',
                  selected: _filterType == TransactionType.expense,
                  color: AppColors.expense,
                  onTap: () {
                    setState(() => _filterType = TransactionType.expense);
                    _performSearch();
                  },
                ),
                const SizedBox(width: 8),
                _TypeFilterChip(
                  label: 'Income',
                  selected: _filterType == TransactionType.income,
                  color: AppColors.income,
                  onTap: () {
                    setState(() => _filterType = TransactionType.income);
                    _performSearch();
                  },
                ),
                const SizedBox(width: 8),
                _TypeFilterChip(
                  label: 'Transfer',
                  selected: _filterType == TransactionType.transfer,
                  color: AppColors.transfer,
                  onTap: () {
                    setState(() => _filterType = TransactionType.transfer);
                    _performSearch();
                  },
                ),
              ],
            ),
          ),

          // Account, Category, Date Range Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                PopupMenuButton<String>(
                  color: AppColors.darkCard,
                  onSelected: (val) {
                    setState(() => _filterAccountId = val == '__ALL__' ? null : val);
                    _performSearch();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: '__ALL__', child: Text('All Accounts')),
                    ...accounts.map((a) => PopupMenuItem(value: a.id, child: Text(a.name))),
                  ],
                  child: _PillFilterButton(
                    icon: Icons.account_balance_wallet_outlined,
                    label: activeAccountName,
                    isActive: _filterAccountId != null,
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  color: AppColors.darkCard,
                  onSelected: (val) {
                    setState(() => _filterCategoryId = val == '__ALL__' ? null : val);
                    _performSearch();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: '__ALL__', child: Text('All Categories')),
                    ...categories.map((c) => PopupMenuItem(value: c.id, child: Text(c.name))),
                  ],
                  child: _PillFilterButton(
                    icon: Icons.category_outlined,
                    label: activeCategoryName,
                    isActive: _filterCategoryId != null,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _pickDateRange,
                  child: _PillFilterButton(
                    icon: Icons.date_range_rounded,
                    label: _dateRange == null
                        ? 'Date Range'
                        : '${DateFormatters.formatDateWithDay(_dateRange!.start).split(' ').take(2).join(' ')} – ${DateFormatters.formatDateWithDay(_dateRange!.end).split(' ').take(2).join(' ')}',
                    isActive: _dateRange != null,
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: AppColors.darkDivider, height: 1),

          // Results
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator(color: AppColors.accentSky))
                : _searchResults.isEmpty
                    ? AppEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching entries',
                        message: _hasActiveFilters
                            ? 'Try adjusting your search keywords or clearing active filters.'
                            : 'Start typing to search across your entire ledger history.',
                        accentColor: AppColors.accentIndigo,
                        actionLabel: _hasActiveFilters ? 'Clear Filters' : null,
                        actionIcon: Icons.refresh_rounded,
                        onAction: _hasActiveFilters ? _clearAllFilters : null,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final tr = _searchResults[index];
                          return TransactionItemTile(
                            transaction: tr,
                            onTap: () async {
                              await TransactionFormModal.show(context, transactionToEdit: tr);
                              _performSearch();
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _TypeFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeFilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? color : Colors.white.withValues(alpha: 0.10),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : AppColors.textSecondaryDark,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _PillFilterButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;

  const _PillFilterButton({
    required this.icon,
    required this.label,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.accentSky : AppColors.textSecondaryDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.accentSky.withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? AppColors.accentSky.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

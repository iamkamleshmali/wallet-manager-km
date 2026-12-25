import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/icon_resolver.dart';
import '../../../core/utils/date_formatters.dart';
import '../../accounts/providers/account_provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../widgets/amount_calculator_keypad.dart';

class TransactionFormModal extends ConsumerStatefulWidget {
  final TransactionType initialType;
  final TransactionModel? transactionToEdit;

  const TransactionFormModal({
    super.key,
    this.initialType = TransactionType.expense,
    this.transactionToEdit,
  });

  static Future<void> show(
    BuildContext context, {
    TransactionType initialType = TransactionType.expense,
    TransactionModel? transactionToEdit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionFormModal(
        initialType: transactionToEdit?.type ?? initialType,
        transactionToEdit: transactionToEdit,
      ),
    );
  }

  @override
  ConsumerState<TransactionFormModal> createState() => _TransactionFormModalState();
}

class _TransactionFormModalState extends ConsumerState<TransactionFormModal> {
  late TransactionType _selectedType;
  late DateTime _selectedDateTime;
  String? _selectedAccountId;
  String? _selectedToAccountId;
  String? _selectedCategoryId;
  String _amountString = '0';
  late final TextEditingController _noteController;
  String? _attachedPhotoPath;
  bool _showKeypad = true;

  final ImagePicker _picker = ImagePicker();

  bool get _isEditing => widget.transactionToEdit != null;

  @override
  void initState() {
    super.initState();
    final edit = widget.transactionToEdit;
    if (edit != null) {
      _selectedType = edit.type;
      _selectedDateTime = edit.dateTime;
      _selectedAccountId = edit.accountId;
      _selectedToAccountId = edit.toAccountId;
      _selectedCategoryId = edit.categoryId;
      _amountString = edit.amount % 1 == 0 ? edit.amount.toInt().toString() : edit.amount.toString();
      _noteController = TextEditingController(text: edit.note ?? '');
      _attachedPhotoPath = edit.photoPath;
      _showKeypad = false;
    } else {
      _selectedType = widget.initialType;
      _selectedDateTime = DateTime.now();
      _noteController = TextEditingController();
      _showKeypad = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final accounts = ref.read(accountsProvider).accounts;
        if (accounts.isNotEmpty) {
          setState(() {
            _selectedAccountId = accounts.first.id;
            if (accounts.length > 1) {
              _selectedToAccountId = accounts[1].id;
            }
          });
        }

        final cats = ref.read(transactionsProvider).categories;
        final matchedCats = cats.where((c) => c.type.name == _selectedType.name).toList();
        if (matchedCats.isNotEmpty) {
          setState(() {
            _selectedCategoryId = matchedCats.first.id;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _addPresetAmount(int add) {
    HapticFeedback.lightImpact();
    final current = double.tryParse(_amountString) ?? 0.0;
    final next = current + add;
    setState(() {
      _amountString = next % 1 == 0 ? next.toInt().toString() : next.toStringAsFixed(2);
    });
  }

  String _dateChipLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormatters.formatDateWithDay(dt);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() => _attachedPhotoPath = picked.path);
      }
    } catch (_) {}
  }

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppColors.expense),
                title: const Text('Take Photo', style: TextStyle(color: AppColors.textPrimaryDark)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.income),
                title: const Text('Choose from Gallery', style: TextStyle(color: AppColors.textPrimaryDark)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accentSky,
              surface: AppColors.darkCard,
              onSurface: AppColors.textPrimaryDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      if (!mounted) return;
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppColors.accentSky,
                surface: AppColors.darkCard,
                onSurface: AppColors.textPrimaryDark,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _saveTransaction() async {
    final double amount = double.tryParse(_amountString) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount greater than 0')),
      );
      return;
    }

    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an account')),
      );
      return;
    }

    if (_selectedType == TransactionType.transfer && _selectedToAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a destination account')),
      );
      return;
    }

    if (_selectedType == TransactionType.transfer && _selectedAccountId == _selectedToAccountId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('From and To accounts must be different')),
      );
      return;
    }

    try {
      HapticFeedback.mediumImpact();
      if (_isEditing) {
        final old = widget.transactionToEdit!;
        final updated = old.copyWith(
          type: _selectedType,
          amount: amount,
          dateTime: _selectedDateTime,
          accountId: _selectedAccountId!,
          toAccountId: _selectedType == TransactionType.transfer ? _selectedToAccountId : null,
          categoryId: _selectedType != TransactionType.transfer ? _selectedCategoryId : null,
          note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
          photoPath: _attachedPhotoPath,
          updatedAt: DateTime.now(),
        );

        await ref.read(transactionsProvider.notifier).updateTransaction(old, updated);
        await ref.read(accountsProvider.notifier).loadAccounts();
      } else {
        final newTransaction = TransactionModel(
          id: const Uuid().v4(),
          type: _selectedType,
          amount: amount,
          dateTime: _selectedDateTime,
          accountId: _selectedAccountId!,
          toAccountId: _selectedType == TransactionType.transfer ? _selectedToAccountId : null,
          categoryId: _selectedType != TransactionType.transfer ? _selectedCategoryId : null,
          note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
          photoPath: _attachedPhotoPath,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await ref.read(transactionsProvider.notifier).addTransaction(newTransaction);
        await ref.read(accountsProvider.notifier).loadAccounts();
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save transaction: $e')),
        );
      }
    }
  }

  Future<void> _deleteTransaction() async {
    if (!_isEditing) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: const Text('Delete Transaction', style: TextStyle(color: AppColors.expense)),
        content: const Text(
          'Are you sure you want to delete this transaction? Account balances will be reverted.',
          style: TextStyle(color: AppColors.textPrimaryDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondaryDark)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(transactionsProvider.notifier).deleteTransaction(widget.transactionToEdit!.id);
      await ref.read(accountsProvider.notifier).loadAccounts();
      if (mounted) Navigator.pop(context);
    }
  }

  Color _typeAccentColor(TransactionType t) {
    switch (t) {
      case TransactionType.expense:
        return AppColors.expense;
      case TransactionType.income:
        return AppColors.income;
      case TransactionType.transfer:
        return AppColors.transfer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).accounts;
    final allCats = ref.watch(transactionsProvider).categories;
    final categories = allCats.where((c) => c.type.name == _selectedType.name).toList();
    final activeColor = _typeAccentColor(_selectedType);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            decoration: BoxDecoration(
              color: const Color(0xF2090D16),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.14), width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag Handle
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),

                  // Header Row: Segmented Pill Toggle + Close (×) / Delete
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 12, 4),
                    child: Row(
                      children: [
                        if (_isEditing)
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense, size: 20),
                            onPressed: _deleteTransaction,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                          )
                        else
                          const SizedBox(width: 36),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                            ),
                            child: Row(
                              children: TransactionType.values.map((t) {
                                final selected = _selectedType == t;
                                final color = _typeAccentColor(t);
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        _selectedType = t;
                                        final matched = allCats.where((c) => c.type.name == t.name).toList();
                                        _selectedCategoryId = matched.isNotEmpty ? matched.first.id : null;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 160),
                                      padding: const EdgeInsets.symmetric(vertical: 7),
                                      decoration: BoxDecoration(
                                        color: selected ? color.withValues(alpha: 0.20) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        t.displayName,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: selected ? color : AppColors.textSecondaryDark,
                                          fontSize: 12.5,
                                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.textSecondaryDark, size: 22),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        ),
                      ],
                    ),
                  ),

                  // Scrollable Body
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Hero Amount Zone (no cramped inner boxes)
                          GestureDetector(
                            onTap: () => setState(() => _showKeypad = !_showKeypad),
                            child: Column(
                              children: [
                                Text(
                                  '₹ $_amountString',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: activeColor,
                                    fontSize: 42,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.2,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [20, 50, 100, 500].map((preset) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: GestureDetector(
                                        onTap: () => _addPresetAmount(preset),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.06),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                                          ),
                                          child: Text(
                                            '+${CurrencyFormatter.defaultSymbol}$preset',
                                            style: const TextStyle(
                                              color: AppColors.textPrimaryDark,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              fontFeatures: [FontFeature.tabularFigures()],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Single-Row Category Picker (for Expense / Income)
                          if (_selectedType != TransactionType.transfer) ...[
                            SizedBox(
                              height: 38,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: categories.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final cat = categories[index];
                                  final isSelected = _selectedCategoryId == cat.id;
                                  final catColor = Color(cat.colorValue);
                                  return GestureDetector(
                                    onTap: () => setState(() => _selectedCategoryId = cat.id),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? catColor.withValues(alpha: 0.20)
                                            : Colors.white.withValues(alpha: 0.05),
                                        borderRadius: BorderRadius.circular(19),
                                        border: Border.all(
                                          color: isSelected
                                              ? catColor.withValues(alpha: 0.55)
                                              : Colors.white.withValues(alpha: 0.10),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircleAvatar(
                                            radius: 10,
                                            backgroundColor: catColor.withValues(alpha: 0.22),
                                            child: Icon(
                                              IconResolver.resolve(cat.iconCodePoint),
                                              size: 12,
                                              color: catColor,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            cat.name,
                                            style: TextStyle(
                                              color: isSelected ? catColor : AppColors.textPrimaryDark,
                                              fontSize: 12.5,
                                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          // Single-Row Account Picker
                          SizedBox(
                            height: 36,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: accounts.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final acc = accounts[index];
                                final isSelected = _selectedAccountId == acc.id;
                                final accColor = Color(acc.colorValue);
                                return GestureDetector(
                                  onTap: () => setState(() => _selectedAccountId = acc.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.accentSky.withValues(alpha: 0.16)
                                          : Colors.white.withValues(alpha: 0.05),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.accentSky.withValues(alpha: 0.45)
                                            : Colors.white.withValues(alpha: 0.10),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          radius: 9,
                                          backgroundColor: accColor.withValues(alpha: 0.22),
                                          child: Icon(
                                            IconResolver.resolve(acc.iconCodePoint, fallback: IconResolver.defaultAccountIcon),
                                            size: 11,
                                            color: accColor,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          acc.name,
                                          style: TextStyle(
                                            color: isSelected ? AppColors.accentSky : AppColors.textPrimaryDark,
                                            fontSize: 12,
                                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          if (_selectedType == TransactionType.transfer) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 36,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: accounts.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final acc = accounts[index];
                                  final isSelected = _selectedToAccountId == acc.id;
                                  final accColor = Color(acc.colorValue);
                                  return GestureDetector(
                                    onTap: () => setState(() => _selectedToAccountId = acc.id),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.transfer.withValues(alpha: 0.18)
                                            : Colors.white.withValues(alpha: 0.05),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.transfer.withValues(alpha: 0.45)
                                              : Colors.white.withValues(alpha: 0.10),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 12,
                                            color: isSelected ? AppColors.transfer : AppColors.textMutedDark,
                                          ),
                                          const SizedBox(width: 4),
                                          CircleAvatar(
                                            radius: 9,
                                            backgroundColor: accColor.withValues(alpha: 0.22),
                                            child: Icon(
                                              IconResolver.resolve(acc.iconCodePoint, fallback: IconResolver.defaultAccountIcon),
                                              size: 11,
                                              color: accColor,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            acc.name,
                                            style: TextStyle(
                                              color: isSelected ? AppColors.transfer : AppColors.textPrimaryDark,
                                              fontSize: 12,
                                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),

                          // Compact Meta Row: Add note... + Today chip + Receipt icon
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _noteController,
                                  onTap: () => setState(() => _showKeypad = false),
                                  style: const TextStyle(color: AppColors.textPrimaryDark, fontSize: 13),
                                  decoration: InputDecoration(
                                    hintText: 'Add note...',
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white.withValues(alpha: 0.06),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _pickDateTime,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.accentSky),
                                      const SizedBox(width: 5),
                                      Text(
                                        _dateChipLabel(_selectedDateTime),
                                        style: const TextStyle(
                                          color: AppColors.textPrimaryDark,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _showImageSourcePicker,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: _attachedPhotoPath != null
                                        ? AppColors.netWorth.withValues(alpha: 0.16)
                                        : Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: _attachedPhotoPath != null
                                          ? AppColors.netWorth.withValues(alpha: 0.45)
                                          : Colors.white.withValues(alpha: 0.12),
                                    ),
                                  ),
                                  child: Icon(
                                    _attachedPhotoPath != null
                                        ? Icons.check_circle_rounded
                                        : Icons.receipt_long_outlined,
                                    size: 18,
                                    color: _attachedPhotoPath != null
                                        ? AppColors.netWorth
                                        : AppColors.textSecondaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (_attachedPhotoPath != null) ...[
                            const SizedBox(height: 10),
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.file(
                                    File(_attachedPhotoPath!),
                                    height: 70,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _attachedPhotoPath = null),
                                    child: const CircleAvatar(
                                      radius: 12,
                                      backgroundColor: Colors.black54,
                                      child: Icon(Icons.close, size: 14, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          if (_showKeypad) ...[
                            const SizedBox(height: 12),
                            AmountCalculatorKeypad(
                              initialValue: _amountString,
                              onChanged: (val) => setState(() => _amountString = val),
                              onDone: () => setState(() => _showKeypad = false),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Full-width Rounded Pill Save Entry CTA pinned above safe-area insets
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                    child: GestureDetector(
                      onTap: _saveTransaction,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.accentSky, AppColors.accentIndigo],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentSky.withValues(alpha: 0.32),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Text(
                          _isEditing ? 'Update Entry' : 'Save Entry',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF060911),
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

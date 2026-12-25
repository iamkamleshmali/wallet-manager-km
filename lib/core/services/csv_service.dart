import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../utils/date_formatters.dart';
import '../../features/accounts/models/account_model.dart';
import '../../features/transactions/models/category_model.dart';
import '../../features/transactions/models/transaction_model.dart';

class CsvImportResult {
  final int imported;
  final int skipped;
  final int failed;

  const CsvImportResult({
    required this.imported,
    required this.skipped,
    required this.failed,
  });
}

class CsvService {
  static final CsvService instance = CsvService._internal();
  CsvService._internal();

  static const List<String> headers = [
    'Transaction ID',
    'Date',
    'Time',
    'Type',
    'Amount',
    'Account',
    'To Account',
    'Category',
    'Note',
    'Adjustment',
    'Account ID',
    'To Account ID',
    'Category ID',
  ];

  /// Builds CSV content from a list of transactions (pure helper for unit tests).
  static String buildCsvFromTransactions(List<TransactionModel> transactions) {
    final rows = <List<dynamic>>[headers];

    for (final tr in transactions) {
      rows.add([
        tr.id,
        DateFormatters.formatDateIso(tr.dateTime),
        DateFormatters.formatTime(tr.dateTime),
        tr.type.displayName,
        tr.amount,
        tr.accountName ?? tr.accountId,
        tr.toAccountName ?? tr.toAccountId ?? '',
        tr.categoryName ?? tr.categoryId ?? '',
        tr.note ?? '',
        tr.isModifiedBalanceAdjustment ? 'Yes' : 'No',
        tr.accountId,
        tr.toAccountId ?? '',
        tr.categoryId ?? '',
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }

  Future<String> exportTransactionsToCsv() async {
    final transactions = await AppDatabase.instance.getAllTransactions();
    final csvData = buildCsvFromTransactions(transactions);

    final tempDir = await getTemporaryDirectory();
    final file = File(
      '${tempDir.path}/wallet_manager_transactions_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    await file.writeAsString(csvData);
    return file.path;
  }

  Future<void> shareCsvExport() async {
    final filePath = await exportTransactionsToCsv();
    await Share.shareXFiles(
      [XFile(filePath)],
      subject: 'Wallet Manager Transactions Export',
      text: 'Here is your exported transactions ledger from Wallet Manager.',
    );
  }

  /// Parses CSV content and returns deduplicated `TransactionModel` entries along
  /// with skipped/failed counts. Pure helper for reliable unit testing.
  static ({
    List<TransactionModel> toImport,
    int skipped,
    int failed,
  }) parseTransactionsForImport({
    required String csvContent,
    required List<AccountModel> accounts,
    required List<CategoryModel> categories,
    required List<TransactionModel> existingTransactions,
  }) {
    final rows = const CsvToListConverter(eol: '\n').convert(
      csvContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n'),
    );
    if (rows.length <= 1) {
      return (toImport: const [], skipped: 0, failed: 0);
    }

    final accountById = {for (final a in accounts) a.id: a};
    final accountByName = {for (final a in accounts) a.name.trim().toLowerCase(): a};
    final categoryById = {for (final c in categories) c.id: c};
    final categoryByName = {
      for (final c in categories) '${c.type.name}:${c.name.trim().toLowerCase()}': c,
    };

    final existingIds = {for (final t in existingTransactions) t.id};
    final existingSignatures = {
      for (final t in existingTransactions) _signatureFor(t),
    };

    final defaultAccountId = accounts.isNotEmpty ? accounts.first.id : '';
    final toImport = <TransactionModel>[];
    int skipped = 0;
    int failed = 0;

    // Skip header row
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.isEmpty || row.every((c) => c.toString().trim().isEmpty)) {
        continue;
      }
      if (row.length < 5) {
        failed++;
        continue;
      }

      try {
        final rawId = row[0].toString().trim();
        final dateStr = row[1].toString().trim();
        final timeStr = row.length > 2 ? row[2].toString().trim() : '';
        final typeStr = row[3].toString().trim().toLowerCase();
        final amount = double.tryParse(row[4].toString().trim().replaceAll(',', ''));
        if (amount == null || amount < 0) {
          failed++;
          continue;
        }

        final accountField = row.length > 5 ? row[5].toString().trim() : '';
        final toAccountField = row.length > 6 ? row[6].toString().trim() : '';
        final categoryField = row.length > 7 ? row[7].toString().trim() : '';
        final note = row.length > 8 ? row[8].toString().trim() : '';
        final isAdjustment = row.length > 9 &&
            row[9].toString().trim().toLowerCase() == 'yes';

        final rawAccountId = row.length > 10 ? row[10].toString().trim() : '';
        final rawToAccountId = row.length > 11 ? row[11].toString().trim() : '';
        final rawCategoryId = row.length > 12 ? row[12].toString().trim() : '';

        TransactionType type = TransactionType.expense;
        if (typeStr.contains('income')) {
          type = TransactionType.income;
        } else if (typeStr.contains('transfer')) {
          type = TransactionType.transfer;
        }

        // Resolve source account (ID first, then name, then fallback)
        AccountModel? account = accountById[rawAccountId] ??
            accountById[accountField] ??
            accountByName[accountField.toLowerCase()];
        final resolvedAccountId = account?.id ?? defaultAccountId;
        if (resolvedAccountId.isEmpty) {
          failed++;
          continue;
        }

        // Resolve destination account for transfers
        String? resolvedToAccountId;
        if (type == TransactionType.transfer) {
          final toAccount = accountById[rawToAccountId] ??
              accountById[toAccountField] ??
              accountByName[toAccountField.toLowerCase()];
          if (toAccount == null || toAccount.id == resolvedAccountId) {
            // Do not insert a broken transfer missing its destination account
            failed++;
            continue;
          }
          resolvedToAccountId = toAccount.id;
        }

        // Resolve category for income/expense
        String? resolvedCategoryId;
        if (type != TransactionType.transfer) {
          final category = categoryById[rawCategoryId] ??
              categoryById[categoryField] ??
              categoryByName['${type.name}:${categoryField.toLowerCase()}'];
          resolvedCategoryId = category?.id;
        }

        final dateTime = _parseDateAndTime(dateStr, timeStr);
        final txId = rawId.isNotEmpty ? rawId : const Uuid().v4();

        final candidate = TransactionModel(
          id: txId,
          type: type,
          amount: amount,
          dateTime: dateTime,
          accountId: resolvedAccountId,
          toAccountId: resolvedToAccountId,
          categoryId: resolvedCategoryId,
          note: note.isEmpty ? null : note,
          isModifiedBalanceAdjustment: isAdjustment,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final signature = _signatureFor(candidate);
        if (existingIds.contains(candidate.id) || existingSignatures.contains(signature)) {
          skipped++;
          continue;
        }

        existingIds.add(candidate.id);
        existingSignatures.add(signature);
        toImport.add(candidate);
      } catch (_) {
        failed++;
      }
    }

    return (toImport: toImport, skipped: skipped, failed: failed);
  }

  Future<CsvImportResult> importTransactionsFromCsv(String csvContent) async {
    final accounts = await AppDatabase.instance.getAccounts();
    final categories = await AppDatabase.instance.getCategories();
    final existing = await AppDatabase.instance.getAllTransactions();

    if (accounts.isEmpty) {
      throw StateError('Create at least one account before importing CSV transactions.');
    }

    final parsed = parseTransactionsForImport(
      csvContent: csvContent,
      accounts: accounts,
      categories: categories,
      existingTransactions: existing,
    );

    int imported = 0;
    int failed = parsed.failed;
    for (final tr in parsed.toImport) {
      try {
        await AppDatabase.instance.insertTransaction(tr);
        imported++;
      } catch (_) {
        failed++;
      }
    }

    return CsvImportResult(
      imported: imported,
      skipped: parsed.skipped,
      failed: failed,
    );
  }

  static DateTime _parseDateAndTime(String dateStr, String timeStr) {
    final baseDate = DateTime.tryParse(dateStr) ?? DateTime.now();
    if (timeStr.isEmpty) return baseDate;

    try {
      final parsedTime = DateFormat('hh:mm a').parseStrict(timeStr);
      return DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        parsedTime.hour,
        parsedTime.minute,
      );
    } catch (_) {
      try {
        final parsed24 = DateFormat('HH:mm').parseStrict(timeStr);
        return DateTime(
          baseDate.year,
          baseDate.month,
          baseDate.day,
          parsed24.hour,
          parsed24.minute,
        );
      } catch (_) {
        return baseDate;
      }
    }
  }

  static String _signatureFor(TransactionModel tr) {
    final date = DateFormatters.formatDateIso(tr.dateTime);
    final time = DateFormat('HH:mm').format(tr.dateTime);
    final note = (tr.note ?? '').trim().toLowerCase();
    return '${tr.type.name}|$date|$time|${tr.amount.toStringAsFixed(2)}|${tr.accountId}|${tr.toAccountId ?? ''}|$note';
  }
}

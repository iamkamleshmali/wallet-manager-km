import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_manager/core/services/csv_service.dart';
import 'package:wallet_manager/features/accounts/models/account_model.dart';
import 'package:wallet_manager/features/transactions/models/category_model.dart';
import 'package:wallet_manager/features/transactions/models/transaction_model.dart';

void main() {
  final now = DateTime(2026, 12, 20, 14, 30);

  final cashAccount = AccountModel(
    id: 'acc_cash',
    name: 'Cash Wallet',
    group: AccountGroup.cash,
    balance: 1000,
    createdAt: now,
    updatedAt: now,
  );

  final bankAccount = AccountModel(
    id: 'acc_bank',
    name: 'HDFC Bank',
    group: AccountGroup.accounts,
    balance: 50000,
    createdAt: now,
    updatedAt: now,
  );

  final foodCategory = CategoryModel(
    id: 'cat_food',
    name: 'Food & Dining',
    type: CategoryType.expense,
    iconCodePoint: 0xe532,
    colorValue: 0xFFFF5E57,
  );

  final salaryCategory = CategoryModel(
    id: 'cat_salary',
    name: 'Salary',
    type: CategoryType.income,
    iconCodePoint: 0xe041,
    colorValue: 0xFF34D399,
  );

  group('CsvService round-trip & deduplication', () {
    test('exports and re-imports expense, income, and transfer preserving metadata', () {
      final original = [
        TransactionModel(
          id: 'tx_1',
          type: TransactionType.expense,
          amount: 450.5,
          dateTime: DateTime(2026, 12, 18, 9, 15),
          accountId: cashAccount.id,
          accountName: cashAccount.name,
          categoryId: foodCategory.id,
          categoryName: foodCategory.name,
          note: 'Breakfast',
          createdAt: now,
          updatedAt: now,
        ),
        TransactionModel(
          id: 'tx_2',
          type: TransactionType.income,
          amount: 75000,
          dateTime: DateTime(2026, 12, 1, 10, 0),
          accountId: bankAccount.id,
          accountName: bankAccount.name,
          categoryId: salaryCategory.id,
          categoryName: salaryCategory.name,
          note: 'December Salary',
          createdAt: now,
          updatedAt: now,
        ),
        TransactionModel(
          id: 'tx_3',
          type: TransactionType.transfer,
          amount: 2000,
          dateTime: DateTime(2026, 12, 19, 18, 45),
          accountId: bankAccount.id,
          accountName: bankAccount.name,
          toAccountId: cashAccount.id,
          toAccountName: cashAccount.name,
          note: 'ATM withdrawal',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final csv = CsvService.buildCsvFromTransactions(original);
      final parsed = CsvService.parseTransactionsForImport(
        csvContent: csv,
        accounts: [cashAccount, bankAccount],
        categories: [foodCategory, salaryCategory],
        existingTransactions: const [],
      );

      expect(parsed.failed, 0);
      expect(parsed.skipped, 0);
      expect(parsed.toImport.length, 3);

      // Expense preserved account, category, and time
      final exp = parsed.toImport.firstWhere((t) => t.id == 'tx_1');
      expect(exp.accountId, cashAccount.id);
      expect(exp.categoryId, foodCategory.id);
      expect(exp.dateTime.hour, 9);
      expect(exp.dateTime.minute, 15);
      expect(exp.note, 'Breakfast');

      // Transfer preserved both source & destination accounts
      final transfer = parsed.toImport.firstWhere((t) => t.id == 'tx_3');
      expect(transfer.type, TransactionType.transfer);
      expect(transfer.accountId, bankAccount.id);
      expect(transfer.toAccountId, cashAccount.id);
      expect(transfer.dateTime.hour, 18);
      expect(transfer.dateTime.minute, 45);
    });

    test('deduplicates rows by ID and by signature on re-import', () {
      final existing = [
        TransactionModel(
          id: 'tx_existing',
          type: TransactionType.expense,
          amount: 250,
          dateTime: DateTime(2026, 12, 10, 12, 0),
          accountId: cashAccount.id,
          accountName: cashAccount.name,
          categoryId: foodCategory.id,
          categoryName: foodCategory.name,
          note: 'Lunch',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      final csvWithSameIdAndSameSig = [
        CsvService.headers.join(','),
        // Same ID
        'tx_existing,2026-12-10,12:00 PM,Expense,250,Cash Wallet,,Food & Dining,Lunch,No,acc_cash,,cat_food',
        // Different ID, identical signature
        'tx_new_id,2026-12-10,12:00 PM,Expense,250,Cash Wallet,,Food & Dining,Lunch,No,acc_cash,,cat_food',
        // Truly new entry
        'tx_unique,2026-12-11,08:30 PM,Expense,120,Cash Wallet,,Food & Dining,Coffee,No,acc_cash,,cat_food',
      ].join('\n');

      final parsed = CsvService.parseTransactionsForImport(
        csvContent: csvWithSameIdAndSameSig,
        accounts: [cashAccount, bankAccount],
        categories: [foodCategory, salaryCategory],
        existingTransactions: existing,
      );

      expect(parsed.toImport.length, 1);
      expect(parsed.toImport.single.id, 'tx_unique');
      expect(parsed.skipped, 2);
      expect(parsed.failed, 0);
    });

    test('rejects transfer rows missing a valid destination account', () {
      final badCsv = [
        CsvService.headers.join(','),
        'tx_bad,2026-12-15,01:00 PM,Transfer,500,Cash Wallet,,Other,Broken,No,acc_cash,,',
      ].join('\n');

      final parsed = CsvService.parseTransactionsForImport(
        csvContent: badCsv,
        accounts: [cashAccount, bankAccount],
        categories: [foodCategory],
        existingTransactions: const [],
      );

      expect(parsed.toImport, isEmpty);
      expect(parsed.failed, 1);
    });
  });
}

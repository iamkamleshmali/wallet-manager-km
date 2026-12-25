import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_manager/core/utils/currency_formatter.dart';
import 'package:wallet_manager/features/accounts/models/account_model.dart';
import 'package:wallet_manager/features/accounts/providers/account_provider.dart';
import 'package:wallet_manager/features/budgets/models/budget_model.dart';
import 'package:wallet_manager/features/transactions/models/transaction_model.dart';
import 'package:wallet_manager/features/transactions/providers/transaction_provider.dart';

void main() {
  final now = DateTime(2026, 12, 25);

  group('AccountsState balance sheet calculations', () {
    test('computes assets, liabilities, and net worth excluding hidden accounts', () {
      final state = AccountsState(
        accounts: [
          AccountModel(
            id: 'cash',
            name: 'Cash',
            group: AccountGroup.cash,
            balance: 5000,
            createdAt: now,
            updatedAt: now,
          ),
          AccountModel(
            id: 'bank',
            name: 'HDFC',
            group: AccountGroup.accounts,
            balance: 45000,
            createdAt: now,
            updatedAt: now,
          ),
          AccountModel(
            id: 'card',
            name: 'Credit Card',
            group: AccountGroup.cards,
            balance: -12000,
            createdAt: now,
            updatedAt: now,
          ),
          AccountModel(
            id: 'excluded',
            name: 'Business Reserve',
            group: AccountGroup.investments,
            balance: 100000,
            includeInNetWorth: false,
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );

      expect(state.totalAssets, 50000);
      expect(state.totalLiabilities, 12000);
      expect(state.netWorth, 38000);
    });
  });

  group('TransactionsState totals', () {
    test('excludes transfers from income and expense totals', () {
      final state = TransactionsState(
        selectedDate: now,
        transactions: [
          TransactionModel(
            id: '1',
            type: TransactionType.income,
            amount: 50000,
            dateTime: now,
            accountId: 'bank',
            createdAt: now,
            updatedAt: now,
          ),
          TransactionModel(
            id: '2',
            type: TransactionType.expense,
            amount: 12500,
            dateTime: now,
            accountId: 'bank',
            createdAt: now,
            updatedAt: now,
          ),
          TransactionModel(
            id: '3',
            type: TransactionType.transfer,
            amount: 10000,
            dateTime: now,
            accountId: 'bank',
            toAccountId: 'cash',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );

      expect(state.totalIncome, 50000);
      expect(state.totalExpense, 12500);
      expect(state.netTotal, 37500);
    });
  });

  group('BudgetProgress indicators', () {
    final budget = BudgetModel(
      id: 'b1',
      categoryId: 'cat_food',
      monthlyLimit: 5000,
      year: 2026,
      month: 12,
      createdAt: now,
      updatedAt: now,
    );

    test('flags normal, near-limit (>=80%), and over-budget states', () {
      final normal = BudgetProgress(budget: budget, spent: 2000);
      expect(normal.isNearLimit, isFalse);
      expect(normal.isOverBudget, isFalse);
      expect(normal.remaining, 3000);

      final near = BudgetProgress(budget: budget, spent: 4200);
      expect(near.isNearLimit, isTrue);
      expect(near.isOverBudget, isFalse);
      expect(near.clampedRatio, closeTo(0.84, 0.001));

      final over = BudgetProgress(budget: budget, spent: 6000);
      expect(over.isOverBudget, isTrue);
      expect(over.isNearLimit, isFalse);
      expect(over.clampedRatio, 1.0);
      expect(over.remaining, -1000);
    });
  });

  group('CurrencyFormatter', () {
    test('formats INR and international currencies cleanly', () {
      expect(CurrencyFormatter.format(142850, symbol: '₹'), '₹1,42,850');
      expect(CurrencyFormatter.formatCompact(250000, symbol: '₹'), '₹2.50L');
      expect(CurrencyFormatter.format(1250.5, symbol: r'$'), r'$1,250.50');
      expect(CurrencyFormatter.formatCompact(1500000, symbol: r'$'), r'$1.50M');
    });
  });
}

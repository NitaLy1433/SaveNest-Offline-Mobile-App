import 'package:flutter_test/flutter_test.dart';

import 'package:savenest/model/transaction.dart';
import 'package:savenest/model/transaction_type.dart';
import 'package:savenest/model/wallet.dart';
import 'package:savenest/service/budget_service.dart';
import 'package:savenest/service/category_service.dart';
import 'package:savenest/service/transaction_service.dart';

void main() {
  group('TransactionService', () {
    test('should add income transaction', () {
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: wallet,
      );
      final transaction = Transaction(
        id: 1,
        title: 'Salary',
        amount: 500,
        date: DateTime(2026, 11, 1),
        type: TransactionType.income,
        categoryId: 1,
      );

      transactionService.addTransaction(transaction);

      expect(transactionService.transactions.length, 1);
      expect(wallet.totalIncome(), 500);
      expect(wallet.balance, 500);
    });

    test('should add expense transaction', () {
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: wallet,
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: 10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );

      transactionService.addTransaction(transaction);

      expect(wallet.totalExpenses(), 10);
      expect(wallet.balance, -10);
    });

    test('should reject zero amount', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: 0,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );

      expect(
        () => transactionService.addTransaction(transaction),
        throwsException,
      );
    });

    test('should reject negative amount', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: -10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );

      expect(
        () => transactionService.addTransaction(transaction),
        throwsException,
      );
    });

    test('should reject invalid category ID', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: 10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 999,
      );

      expect(
        () => transactionService.addTransaction(transaction),
        throwsException,
      );
    });

    test('should reject income using expense category', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Salary',
        amount: 500,
        date: DateTime(2026, 11, 1),
        type: TransactionType.income,
        categoryId: 6,
      );

      expect(
        () => transactionService.addTransaction(transaction),
        throwsException,
      );
    });

    test('should reject expense using income category', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Food',
        amount: 10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 1,
      );

      expect(
        () => transactionService.addTransaction(transaction),
        throwsException,
      );
    });

    test('should reject duplicated transaction ID', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: 10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );

      transactionService.addTransaction(transaction);

      final duplicate = Transaction(
        id: 1,
        title: 'Dinner',
        amount: 20,
        date: DateTime(2026, 11, 2),
        type: TransactionType.expense,
        categoryId: 6,
      );

      expect(
        () => transactionService.addTransaction(duplicate),
        throwsException,
      );
    });

    test('should update transaction', () {
      final categoryService = CategoryService();
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: 10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );

      transactionService.addTransaction(transaction);

      transactionService.updateTransaction(
        id: 1,
        title: 'Dinner',
        amount: 20,
        date: DateTime(2026, 11, 2),
        type: TransactionType.expense,
        categoryId: 7,
        description: 'Dinner with a friend',
      );

      expect(transaction.title, 'Dinner');
      expect(transaction.amount, 20);
      expect(transaction.categoryId, 7);
      expect(transaction.description, 'Dinner with a friend');
      expect(categoryService.getCategoryById(6)!.transactions, isEmpty);
      expect(
        categoryService.getCategoryById(7)!.transactions,
        contains(same(transaction)),
      );
    });

    test('should reject updating with invalid amount', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: 10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );

      transactionService.addTransaction(transaction);

      expect(
        () => transactionService.updateTransaction(
          id: 1,
          title: 'Lunch',
          amount: 0,
          date: DateTime(2026, 11, 1),
          type: TransactionType.expense,
          categoryId: 6,
          description: 'Lunch at a restaurant',
        ),
        throwsException,
      );
    });

    test('should delete transaction', () {
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: wallet,
      );
      final transaction = Transaction(
        id: 1,
        title: 'Lunch',
        amount: 10,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );

      transactionService.addTransaction(transaction);
      transactionService.deleteTransaction(1);

      expect(transactionService.transactions, isEmpty);
      expect(wallet.transactions, isEmpty);
    });

    test('should calculate total income and expenses', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      transactionService.addTransaction(
        Transaction(
          id: 1,
          title: 'Salary',
          amount: 500,
          date: DateTime(2026, 11, 1),
          type: TransactionType.income,
          categoryId: 1,
        ),
      );

      transactionService.addTransaction(
        Transaction(
          id: 2,
          title: 'Food',
          amount: 20,
          date: DateTime(2026, 11, 2),
          type: TransactionType.expense,
          categoryId: 6,
        ),
      );

      expect(transactionService.calculateTotalIncome(), 500);
      expect(transactionService.calculateTotalExpenses(), 20);
      expect(transactionService.calculateBalance(), 480);
    });

    test('keeps history and all linked models in sync when deleting', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final transaction = Transaction(
        id: 9,
        title: 'Lunch',
        amount: 15,
        date: DateTime(2026, 11, 1),
        type: TransactionType.expense,
        categoryId: 6,
      );
      transactionService.addTransaction(transaction);
      final budgetService = BudgetService(
        transactionService: transactionService,
      );
      budgetService.setBudget(month: 11, year: 2026, limit: 500);
      final budget = budgetService.getBudget(11, 2026)!;

      expect(transactionService.transactions, contains(same(transaction)));
      expect(
        categoryService.getCategoryById(6)!.transactions,
        contains(same(transaction)),
      );
      expect(budget.transactions, contains(same(transaction)));
      transactionService.deleteTransaction(9);

      expect(transactionService.transactions, isEmpty);
      expect(wallet.transactions, isEmpty);
      expect(categoryService.getCategoryById(6)!.transactions, isEmpty);
      expect(budget.transactions, isEmpty);
    });

    test('rejects an empty title and non-finite amount', () {
      final transactionService = TransactionService(
        categoryService: CategoryService(),
        wallet: Wallet(id: 1, name: 'Main Wallet'),
      );
      expect(
        () => transactionService.addTransaction(
          Transaction(
            id: 1,
            title: '  ',
            amount: 10,
            date: DateTime(2026, 11, 1),
            type: TransactionType.expense,
            categoryId: 6,
          ),
        ),
        throwsException,
      );
      expect(
        () => transactionService.addTransaction(
          Transaction(
            id: 2,
            title: 'Invalid amount',
            amount: double.infinity,
            date: DateTime(2026, 11, 1),
            type: TransactionType.expense,
            categoryId: 6,
          ),
        ),
        throwsException,
      );
    });
  });
}

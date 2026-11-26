import 'package:flutter_test/flutter_test.dart';

import 'package:savenest/model/transaction.dart';
import 'package:savenest/model/transaction_type.dart';
import 'package:savenest/model/wallet.dart';
import 'package:savenest/service/budget_service.dart';
import 'package:savenest/service/category_service.dart';
import 'package:savenest/service/transaction_service.dart';

void main() {
  group('BudgetService', () {
    test('calculates monthly spending even before a budget is set', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      transactionService.addTransaction(
        Transaction(
          id: 1,
          title: 'Food',
          amount: 25,
          date: DateTime(2026, 11, 5),
          type: TransactionType.expense,
          categoryId: 6,
        ),
      );

      expect(budgetService.getBudget(11, 2026), isNull);
      expect(budgetService.calculateSpentAmount(11, 2026), 25);
      expect(
        () => budgetService.calculateRemainingBudget(11, 2026),
        throwsException,
      );
    });

    test('should create monthly budget', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      budgetService.setBudget(month: 11, year: 2026, limit: 500);

      expect(budgetService.getBudget(11, 2026), isNotNull);
    });

    test('should reject zero budget limit', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      expect(
        () => budgetService.setBudget(month: 11, year: 2026, limit: 0),
        throwsException,
      );
    });

    test('should reject negative budget limit', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      expect(
        () => budgetService.setBudget(month: 11, year: 2026, limit: -100),
        throwsException,
      );
    });

    test('should reject invalid month', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      expect(
        () => budgetService.setBudget(month: 13, year: 2026, limit: 500),
        throwsException,
      );
    });

    test('should reject duplicated monthly budget', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      budgetService.setBudget(month: 11, year: 2026, limit: 500);

      expect(
        () => budgetService.setBudget(month: 11, year: 2026, limit: 1000),
        throwsException,
      );
    });

    test('should update monthly budget', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      budgetService.setBudget(month: 11, year: 2026, limit: 500);

      budgetService.updateBudget(month: 11, year: 2026, newLimit: 800);

      expect(budgetService.getBudget(11, 2026)?.limit, 800);
    });

    test('should calculate monthly expenses', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      transactionService.addTransaction(
        Transaction(
          id: 1,
          title: 'Food',
          amount: 50,
          date: DateTime(2026, 11, 5),
          type: TransactionType.expense,
          categoryId: 6,
        ),
      );

      transactionService.addTransaction(
        Transaction(
          id: 2,
          title: 'Cafe',
          amount: 20,
          date: DateTime(2026, 11, 10),
          type: TransactionType.expense,
          categoryId: 7,
        ),
      );

      transactionService.addTransaction(
        Transaction(
          id: 3,
          title: 'Food in December',
          amount: 100,
          date: DateTime(2026, 12, 5),
          type: TransactionType.expense,
          categoryId: 6,
        ),
      );

      budgetService.setBudget(month: 11, year: 2026, limit: 500);

      expect(budgetService.calculateSpentAmount(11, 2026), 70);
    });

    test('should calculate remaining budget', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      transactionService.addTransaction(
        Transaction(
          id: 1,
          title: 'Food',
          amount: 50,
          date: DateTime(2026, 11, 5),
          type: TransactionType.expense,
          categoryId: 6,
        ),
      );

      budgetService.setBudget(month: 11, year: 2026, limit: 500);

      expect(budgetService.calculateRemainingBudget(11, 2026), 450);
    });

    test('should detect over budget', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      transactionService.addTransaction(
        Transaction(
          id: 1,
          title: 'Food',
          amount: 600,
          date: DateTime(2026, 11, 5),
          type: TransactionType.expense,
          categoryId: 6,
        ),
      );

      budgetService.setBudget(month: 11, year: 2026, limit: 500);

      expect(budgetService.isOverBudget(11, 2026), isTrue);
    });

    test('should not count income as spending', () {
      final categoryService = CategoryService();
      final wallet = Wallet(id: 1, name: 'Main Wallet');
      final transactionService = TransactionService(
        categoryService: categoryService,
        wallet: wallet,
      );
      final budgetService = BudgetService(
        transactionService: transactionService,
      );

      transactionService.addTransaction(
        Transaction(
          id: 1,
          title: 'Salary',
          amount: 1000,
          date: DateTime(2026, 11, 5),
          type: TransactionType.income,
          categoryId: 1,
        ),
      );

      budgetService.setBudget(month: 11, year: 2026, limit: 500);

      expect(budgetService.calculateSpentAmount(11, 2026), 0);
    });

    test(
      'calculates zero remaining budget when spending reaches the limit',
      () {
        final categoryService = CategoryService();
        final wallet = Wallet(id: 1, name: 'Main Wallet');
        final transactionService = TransactionService(
          categoryService: categoryService,
          wallet: wallet,
        );
        final budgetService = BudgetService(
          transactionService: transactionService,
        );

        final transaction = Transaction(
          id: 1,
          title: 'Food',
          amount: 100,
          date: DateTime(2026, 11, 5),
          type: TransactionType.expense,
          categoryId: 6,
        );
        transactionService.addTransaction(transaction);
        budgetService.setBudget(month: 11, year: 2026, limit: 100);
        final budget = budgetService.getBudget(11, 2026)!;

        expect(budgetService.calculateRemainingBudget(11, 2026), 0);
        expect(budgetService.isOverBudget(11, 2026), isTrue);
        expect(budget.isOverBudget, isTrue);
      },
    );

    test(
      'moves a transaction between monthly budget collections on update',
      () {
        final categoryService = CategoryService();
        final wallet = Wallet(id: 1, name: 'Main Wallet');
        final transactionService = TransactionService(
          categoryService: categoryService,
          wallet: wallet,
        );
        final budgetService = BudgetService(
          transactionService: transactionService,
        );

        final transaction = Transaction(
          id: 1,
          title: 'Food',
          amount: 50,
          date: DateTime(2026, 11, 5),
          type: TransactionType.expense,
          categoryId: 6,
        );
        transactionService.addTransaction(transaction);
        budgetService.setBudget(month: 11, year: 2026, limit: 500);
        budgetService.setBudget(month: 12, year: 2026, limit: 500);
        final november = budgetService.getBudget(11, 2026)!;
        final december = budgetService.getBudget(12, 2026)!;

        transactionService.updateTransaction(
          id: 1,
          title: 'December food',
          amount: 50,
          date: DateTime(2026, 12, 2),
          type: TransactionType.expense,
          categoryId: 6,
          description: 'Dinner with a friend',
        );

        expect(november.transactions, isEmpty);
        expect(december.transactions, contains(same(transaction)));
        expect(budgetService.calculateSpentAmount(11, 2026), 0);
        expect(budgetService.calculateSpentAmount(12, 2026), 50);
      },
    );
  });
}

import '../model/monthly_budget.dart';
import '../model/transaction.dart';
import '../model/transaction_type.dart';
import 'transaction_service.dart';

class BudgetService {
  final List<MonthlyBudget> budgets = [];
  final TransactionService transactionService;

  BudgetService({required this.transactionService});

  void setBudget({
    required int month,
    required int year,
    required double limit,
  }) {
    if (limit <= 0) {
      throw Exception('Budget limit must be greater than zero.');
    }

    if (month < 1 || month > 12) {
      throw Exception('Month must be between 1 and 12.');
    }

    if (year < 1) {
      throw Exception('Invalid year.');
    }

    final existingBudget = getBudget(month, year);

    if (existingBudget != null) {
      throw Exception('Budget for this month already exists.');
    }

    budgets.add(
      MonthlyBudget(
        month: month,
        year: year,
        limit: limit,
      ),
    );
  }

  
  void updateBudget({
    required int month,
    required int year,
    required double newLimit,
  }) {
    if (newLimit <= 0) {
      throw Exception('Budget limit must be greater than zero.');
    }

    final budget = getBudget(month, year);

    if (budget == null) {
      throw Exception('Budget not found.');
    }

    budget.limit = newLimit;
  }

 
  MonthlyBudget? getBudget(int month, int year) {
    try {
      return budgets.firstWhere(
        (budget) => budget.month == month && budget.year == year,
      );
    } catch (_) {
      return null;
    }
  }


  List<MonthlyBudget> getAllBudgets() {
    return List.unmodifiable(budgets);
  }


  List<Transaction> getMonthlyExpenses(int month, int year) {
    return transactionService.transactions.where((transaction) {
      return transaction.type == TransactionType.expense &&
          transaction.date.month == month &&
          transaction.date.year == year;
    }).toList();
  }

  
  double calculateSpentAmount(int month, int year) {
    return getMonthlyExpenses(month, year).fold(
      0.0,
      (total, transaction) => total + transaction.amount,
    );
  }


  double calculateRemainingBudget(int month, int year) {
    final budget = getBudget(month, year);

    if (budget == null) {
      throw Exception('Budget not found.');
    }

    return budget.limit - calculateSpentAmount(month, year);
  }


  bool isOverBudget(int month, int year) {
    final budget = getBudget(month, year);

    if (budget == null) {
      throw Exception('Budget not found.');
    }

    return calculateSpentAmount(month, year) > budget.limit;
  }
}
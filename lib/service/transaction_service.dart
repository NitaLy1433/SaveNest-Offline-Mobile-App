import '../model/category.dart';
import '../model/transaction.dart';
import '../model/transaction_type.dart';
import '../model/wallet.dart';
import 'category_service.dart';

class TransactionService {
  final List<Transaction> transactions = [];
  final CategoryService categoryService;
  final Wallet wallet;

  TransactionService({
    required this.categoryService,
    required this.wallet,
  });

  
  void _validateTransaction({
    required double amount,
    required TransactionType type,
    required int categoryId,
  }) {
    if (amount <= 0) {
      throw Exception('Transaction amount must be greater than zero.');
    }

    final category = categoryService.getCategoryById(categoryId);

    if (category == null) {
      throw Exception('Category not found.');
    }

    final expectedCategoryType = type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;

    if (category.type != expectedCategoryType) {
      throw Exception('Transaction type does not match category type.');
    }
  }

 
  void addTransaction(Transaction transaction) {
    final categoryId = transaction.categoryId;
    if (categoryId == null) {
      throw Exception('Transaction category is required.');
    }

    _validateTransaction(
      amount: transaction.amount,
      type: transaction.type,
      categoryId: categoryId,
    );

    if (transactions.any((t) => t.id == transaction.id)) {
      throw Exception('Transaction ID already exists.');
    }

    final category = categoryService.getCategoryById(categoryId)!;

    transactions.add(transaction);
    wallet.addTransaction(transaction);
    category.addTransaction(transaction);
  }

  
  void updateTransaction({
    required int id,
    required String title,
    required double amount,
    required DateTime date,
    required TransactionType type,
    required int categoryId, required String description,
  }) {
    final transaction = getTransactionById(id);

    if (transaction == null) {
      throw Exception('Transaction not found.');
    }

    _validateTransaction(
      amount: amount,
      type: type,
      categoryId: categoryId,
    );

    final oldCategoryId = transaction.categoryId;
    final oldCategory = oldCategoryId == null ? null: categoryService.getCategoryById(oldCategoryId);
    final newCategory = categoryService.getCategoryById(categoryId)!;

    
    if (oldCategoryId != categoryId) {
      oldCategory?.removeTransaction(transaction);
      newCategory.addTransaction(transaction);
    }

    transaction.title = title;
    transaction.amount = amount;
    transaction.date = date;
    transaction.type = type;
    transaction.categoryId = categoryId;
  }

  
  void deleteTransaction(int id) {
    final transaction = getTransactionById(id);

    if (transaction == null) {
      throw Exception('Transaction not found.');
    }

    final categoryId = transaction.categoryId;
    final category = categoryId == null ? null : categoryService.getCategoryById(categoryId);

    transactions.remove(transaction);
    wallet.removeTransaction(transaction);
    category?.removeTransaction(transaction);
  }

  
  Transaction? getTransactionById(int id) {
    try {
      return transactions.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  
  List<Transaction> getAllTransactions() {
    return List.unmodifiable(transactions);
  }

  
  List<Transaction> getTransactionsByType(TransactionType type) {
    return transactions.where((t) => t.type == type).toList();
  }
  List<Transaction> getTransactionsByCategory(int categoryId) {
    return transactions.where((t) => t.categoryId == categoryId).toList();
  }

  
  double calculateTotalIncome() {
    return transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (total, t) => total + t.amount);
  }

  
  double calculateTotalExpenses() {
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (total, t) => total + t.amount);
  }

 
  double calculateBalance() {
    return calculateTotalIncome() - calculateTotalExpenses();
  }
}
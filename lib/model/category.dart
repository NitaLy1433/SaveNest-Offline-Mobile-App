import 'transaction.dart';
import 'transaction_type.dart';

enum CategoryType { income, expense }

class Category {
  final int id;
  String name;
  final bool isCustom;
  final CategoryType type;
  final List<Transaction> transactions;

  Category({
    required this.id,
    required this.name,
    required this.isCustom,
    required this.type,
    List<Transaction>? transactions,
  }) : transactions = transactions ?? [];

  void addTransaction(Transaction transaction) {
    if (transaction.categoryId != id) {
      throw Exception('Transaction category does not match this category.');
    }
    final expectedType = type == CategoryType.income
        ? TransactionType.income
        : TransactionType.expense;
    if (transaction.type != expectedType) {
      throw Exception('Transaction type does not match this category.');
    }
    if (!transactions.contains(transaction)) {
      transactions.add(transaction);
    }
  }

  void removeTransaction(Transaction transaction) {
    transactions.remove(transaction);
  }

  double calculateTotalAmount() {
    return transactions.fold(
      0.0,
      (total, transaction) => total + transaction.amount,
    );
  }
}

import 'transaction.dart';
import 'transaction_type.dart';

class MonthlyBudget {
  final int month;
  final int year;
  double limit;
  final List<Transaction> transactions;

  MonthlyBudget({
    required this.month,
    required this.year,
    required this.limit,
    List<Transaction>? transactions,
  }) : transactions = (transactions ?? [])
  .where(
    (transaction) =>
    transaction.date.month == month &&
    transaction.date.year == year,
    )
    .toList();

  void addTransaction(Transaction transaction) {
    if (transaction.date.month != month || transaction.date.year != year) {
      throw Exception('Transaction date does not match this budget.');
    }
    if (!transactions.contains(transaction)) transactions.add(transaction);
  }

  void removeTransaction(Transaction transaction) {
    transactions.remove(transaction);
  }

  double calculateSpentAmount() {
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (total, t) => total + t.amount);
  }

  double calculateRemainingBudget() => limit - calculateSpentAmount();

  double get remainingBudget => calculateRemainingBudget();

  bool get isOverBudget => calculateSpentAmount() >= limit;
}

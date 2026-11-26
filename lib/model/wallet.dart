import 'transaction.dart';
import 'transaction_type.dart';

class Wallet{
  final int id;
  String name;
  final List<Transaction> transactions;

  Wallet({ required this.id, required this.name, List<Transaction>? transactions}) : transactions = transactions ?? [];

  void addTransaction(Transaction transaction){
    if (!transactions.contains(transaction)) {
      transactions.add(transaction);
    }
  }
  void removeTransaction(Transaction transaction){
    transactions.remove(transaction);
  }

  double totalIncome() {
    return transactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (total, t) => total + t.amount);
  }

  double totalExpenses() {
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (total, t) => total + t.amount);
  }

  double get balance => totalIncome() - totalExpenses();
}
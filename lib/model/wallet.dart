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
  
}
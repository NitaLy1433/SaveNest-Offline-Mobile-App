import 'transaction.dart';

enum CategoryType{
  income,
  expense
}

class Category{
  final int id;
  String name;
  final bool isCustom;
  final CategoryType type;
  final List<Transaction> transactions;

  Category({ required this.id, required this.name, required this.isCustom, required this.type, List<Transaction>? transactions}) : transactions = transactions ?? [];

  void addTransaction(Transaction transaction){
    if (!transactions.contains(transaction)) {
      transactions.add(transaction);
    }
  }
  void removeTransaction(Transaction transaction){
    transactions.remove(transaction);
  }
  double calculateTotalAmount(){
    return transactions.fold(0.0, (total, transaction)=> total + transaction.amount);
  }
}
import 'transaction_type.dart';

class Transaction{
  final String id;
  String title;
  double amount;
  DateTime date;
  TransactionType type;
  int? categoryId;

  Transaction({ required this.id,required this.title,required this.amount, required this.date,required this.type,this.categoryId});
  

}
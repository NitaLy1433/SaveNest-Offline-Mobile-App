import 'transaction_type.dart';

class Transaction {
  final int id;
  String title;
  double amount;
  DateTime date;
  TransactionType type;
  int categoryId;
  String? description;

  Transaction({required this.id, required this.title, required this.amount,required this.date, required this.type, required this.categoryId, this.description });

  void updateDetails({
    String? title,
    double? amount,
    DateTime? date,
    TransactionType? type,
    int? categoryId,
    String? description,
    bool clearDescription = false,
  }) {
    if (title != null) this.title = title;
    if (amount != null) this.amount = amount;
    if (date != null) this.date = date;
    if (type != null) this.type = type;
    if (categoryId != null) this.categoryId = categoryId;
    if (description != null) this.description = description;
    if (clearDescription) this.description = null;
  }
}

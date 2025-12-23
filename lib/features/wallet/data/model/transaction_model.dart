import '../../domain/entities/transaction.dart';

class TransactionModel {
  final String title;
  final double amount;
  final DateTime date;
  final String type;

  TransactionModel({
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      title: json['title'],
      amount: json['amount'].toDouble(),
      date: DateTime.parse(json['date']),
      type: json['type'],
    );
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      title: map['title'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      date: (map['date'] ).toDate(),
      type: map['type'] ?? '',
    );
  }

  Transaction toEntity() {
    return Transaction(
      title: title,
      amount: amount,
      date: date,
      type: type,
    );
  }
}

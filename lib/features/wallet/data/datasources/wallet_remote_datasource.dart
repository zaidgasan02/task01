import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task01/features/wallet/data/model/transaction_model.dart';
class WalletRemoteDatasource {
  final FirebaseFirestore firestore;

  WalletRemoteDatasource({required this.firestore});

  Future<double> getBalance(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();
    return doc.data()?['balance']?.toDouble() ?? 0;
  }

  Future<List<TransactionModel>> getLastTransactions(String userId, {int limit = 5}) async {
    final snapshot = await firestore
        .collection('users')
        .doc(userId)
        .collection('transactions')
        .orderBy('date', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => TransactionModel.fromMap(doc.data())).toList();
  }
}

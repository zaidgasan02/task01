import '../entities/transaction.dart';

abstract class WalletRepository {
  Future<double> getBalance(String userId);
  Future<List<Transaction>> getLastTransactions(String userId);
}

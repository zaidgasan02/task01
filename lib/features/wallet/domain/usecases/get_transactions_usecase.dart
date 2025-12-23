import '../repositories/wallet_repository.dart';
import '../entities/transaction.dart';

class GetTransactionsUseCase {
  final WalletRepository repository;

  GetTransactionsUseCase(this.repository);

  Future<List<Transaction>> call(String userId) => repository.getLastTransactions(userId);
}

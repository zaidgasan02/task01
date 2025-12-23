import '../../domain/entities/transaction.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_datasource.dart';

class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDatasource remote;

  WalletRepositoryImpl(this.remote);

  @override
  Future<double> getBalance(String userId) {
    return remote.getBalance(userId);
  }

  @override
  Future<List<Transaction>> getLastTransactions(String userId) async {
    final models = await remote.getLastTransactions(userId);

    return models.map((model) => model.toEntity()).toList();
  }

  Future<List<Transaction>> getTransactions(String userId) async {
    final models = await remote.getLastTransactions(userId);

    return models.map((model) => model.toEntity()).toList();
  }
}

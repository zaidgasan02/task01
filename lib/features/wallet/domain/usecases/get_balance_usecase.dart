import 'package:task01/features/wallet/domain/repositories/wallet_repository.dart';

class GetBalanceUseCase {
  final WalletRepository repository;  

  GetBalanceUseCase(this.repository);

  Future<double> call(String userId) {
    return repository.getBalance(userId);
  }
}

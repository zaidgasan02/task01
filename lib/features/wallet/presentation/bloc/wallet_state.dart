import 'package:task01/features/wallet/domain/entities/transaction.dart';


abstract class WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final double balance;
  final List<Transaction> transactions;
  final bool isHidden;

  WalletLoaded({
    required this.balance,
    required this.transactions,
    required this.isHidden,
  });
}

class WalletError extends WalletState {}

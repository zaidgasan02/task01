abstract class WalletEvent {}

class LoadWallet extends WalletEvent {}

class TogglePrivacy extends WalletEvent {}

class AddTransactionEvent extends WalletEvent {
  final String title;
  final double amount;

  AddTransactionEvent({required this.title, required this.amount});
}

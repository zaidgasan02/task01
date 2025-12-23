import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task01/features/wallet/domain/entities/transaction.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';
import '../../domain/usecases/get_balance_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetBalanceUseCase getBalance;
  final GetTransactionsUseCase getTransactions;

  double balance = 0;
  List<Transaction> transactions = [];
  bool isHidden = true;

  WalletBloc({
    required this.getBalance,
    required this.getTransactions,
  }) : super(WalletLoading()) {
    on<LoadWallet>(_onLoadWallet);
    on<TogglePrivacy>(_onTogglePrivacy);
  }

  Future<void> _onLoadWallet(
    LoadWallet event,
    Emitter<WalletState> emit,
  ) async {
    emit(WalletLoading());

    try {
       final userId = FirebaseAuth.instance.currentUser!.uid;

      final bal = await getBalance(userId);

       final txs = await getTransactions(userId);

      balance = bal;
      transactions = txs; 

      emit(
        WalletLoaded(
          balance: balance,
          transactions: transactions,
          isHidden: isHidden,
        ),
      );
    } catch (e) {
      emit(
        WalletLoaded(
          balance: balance,
          transactions: [],
          isHidden: isHidden,
        ),
      );
    }
  }

  void _onTogglePrivacy(
    TogglePrivacy event,
    Emitter<WalletState> emit,
  ) {
    isHidden = !isHidden;

    emit(
      WalletLoaded(
        balance: balance,
        transactions: transactions,
        isHidden: isHidden,
      ),
    );
  }
}

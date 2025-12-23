import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task01/core/security/biometric_service.dart';
import 'package:task01/features/wallet/domain/usecases/get_balance_usecase.dart';
import 'package:task01/features/wallet/domain/usecases/get_transactions_usecase.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:task01/features/wallet/domain/entities/transaction.dart';
import 'package:task01/features/wallet/presentation/pages/transfer_screen.dart';

class WalletScreen extends StatefulWidget {
  final GetBalanceUseCase getBalanceUseCase;
  final GetTransactionsUseCase getTransactionsUseCase;
  final BiometricService biometricService;

  const WalletScreen({
    super.key,
    required this.getBalanceUseCase,
    required this.getTransactionsUseCase,
    required this.biometricService,
  });

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with WidgetsBindingObserver {
  DateTime? _backgroundTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundTime = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_backgroundTime != null &&
          DateTime.now().difference(_backgroundTime!).inMinutes >= 2) {
        _authenticate();
      }
    }
  }

  Future<void> _authenticate() async {
    final success = await widget.biometricService.authenticate();
    if (!success) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WalletBloc(
        getBalance: widget.getBalanceUseCase,
        getTransactions: widget.getTransactionsUseCase,
      )..add(LoadWallet()),
      child: Scaffold(
        backgroundColor: const Color(0xFF4B0082),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Header(),
                const SizedBox(height: 30),
                const _BalanceCard(),
                const SizedBox(height: 40),
                const _TransactionsSection(),
                //      const Spacer(),
                /*  TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: context.read<WalletBloc>(),
                          child: const TransactionScreen(),
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Transfer Money",
                    style: TextStyle(color: Colors.white),
                  ),
                ),*/
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "My Wallet",
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        CircleAvatar(
          radius: 22,
          backgroundColor: Colors.white24,
          child: Icon(Icons.person, color: Colors.white),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state is WalletLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is WalletLoaded) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Current Balance",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.isHidden
                          ? "****"
                          : "\$${state.balance.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_red_eye),
                      onPressed: () =>
                          context.read<WalletBloc>().add(TogglePrivacy()),
                    ),
                  ],
                ),
              ],
            );
          }
          return const Text("Error");
        },
      ),
    );
  }
}

class _TransactionsSection extends StatelessWidget {
  const _TransactionsSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, state) {
        if (state is WalletLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is WalletLoaded) {
          if (state.transactions.isEmpty) {
            return const Text(
              "No transactions yet",
              style: TextStyle(color: Colors.white70),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: state.transactions
                .map<Widget>(
                  (Transaction tx) =>
                      _TransactionTile(title: tx.title, amount: tx.amount),
                )
                .toList(),
          );
        }
        return const Text(
          "Something went wrong",
          style: TextStyle(color: Colors.white),
        );
      },
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final String title;
  final double amount;

  const _TransactionTile({required this.title, required this.amount});

  @override
  Widget build(BuildContext context) {
    final bool isPositive = amount >= 0;
    final Color color = isPositive ? Colors.green : Colors.red;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(
            isPositive ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
        title: Text(title),
        trailing: Text(
          "${isPositive ? '+' : ''}\$${amount.toStringAsFixed(2)}",
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

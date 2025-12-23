import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_state.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  void _sendTransaction(WalletLoaded walletState) {
    String email = emailController.text.trim();
    double amount = double.tryParse(amountController.text.trim()) ?? 0;

     List<String> usersEmails = ['test1@example.com', 'test2@example.com'];
    if (!usersEmails.contains(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('البريد الإلكتروني غير موجود')),
      );
      return;
    }

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مبلغ صحيح')),
      );
      return;
    }

    if (amount > walletState.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرصيد غير كافي')),
      );
      return;
    }

     context.read<WalletBloc>().add(
          AddTransactionEvent(
            title: 'Transfer to $email',
            amount: -amount,
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إرسال المبلغ بنجاح')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Money')),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state is WalletLoaded) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Recipient Email',
                    ),
                  ),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _sendTransaction(state),
                    child: const Text('Send'),
                  ),
                  const SizedBox(height: 20),
                  Text('Current Balance: \$${state.balance.toStringAsFixed(2)}'),
                ],
              ),
            );
          } else if (state is WalletLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return const Center(child: Text('Error'));
        },
      ),
    );
  }
}

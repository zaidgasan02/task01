import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task01/core/security/biometric_service.dart';
import 'package:task01/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:task01/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:task01/features/auth/domain/usecases/login_usecase.dart';
import 'package:task01/features/auth/presentation/pages/login_page.dart';
import 'package:task01/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:task01/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:task01/features/wallet/domain/usecases/get_balance_usecase.dart';
import 'package:task01/features/wallet/domain/usecases/get_transactions_usecase.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:task01/features/wallet/presentation/bloc/wallet_event.dart';
 import 'package:task01/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final walletRepository = WalletRepositoryImpl(
    WalletRemoteDatasource(firestore: FirebaseFirestore.instance),
  );

  final authRepository = AuthRepositoryImpl(
    AuthRemoteDataSource(FirebaseAuth.instance),
  );

  final loginUseCase = LoginUseCase(authRepository);
  final getBalanceUseCase = GetBalanceUseCase(walletRepository);
  final getTransactionsUseCase = GetTransactionsUseCase(walletRepository);

  runApp(
    MyApp(
      loginUseCase: loginUseCase,
      getBalanceUseCase: getBalanceUseCase,
      getTransactionsUseCase: getTransactionsUseCase,
    ),
  );
}

class MyApp extends StatelessWidget {
  final LoginUseCase loginUseCase;
  final GetBalanceUseCase getBalanceUseCase;
  final GetTransactionsUseCase getTransactionsUseCase;

  const MyApp({
    super.key,
    required this.loginUseCase,
    required this.getBalanceUseCase,
    required this.getTransactionsUseCase,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WalletBloc>(
          create: (_) => WalletBloc(
            getBalance: getBalanceUseCase,
            getTransactions: getTransactionsUseCase,
          )..add(LoadWallet()),
        ),
      ],
      child: MaterialApp(
        title: 'PayLite Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: LoginScreen(loginUseCase: loginUseCase),
        /*WalletScreen(
          getBalanceUseCase: getBalanceUseCase,
          getTransactionsUseCase: getTransactionsUseCase,
          biometricService: BiometricService(),
        ),*/
      ),
    );
  }
}

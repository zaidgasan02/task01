import 'package:task01/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:task01/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;

  AuthRepositoryImpl(this.remote);

  @override
  Future<void> login(String email, String password) {
    return remote.login(
      email: email,
      password: password,
    );
  }

  @override
  bool isLoggedIn() {
    return remote.isLoggedIn();
  }

  @override
  Future<void> logout() {
    return remote.logout();
  }
}

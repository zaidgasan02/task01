import 'package:firebase_auth/firebase_auth.dart';

class AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;

  AuthRemoteDataSource(this.firebaseAuth);

  Future<void> login({required String email, required String password}) async {
    await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  bool isLoggedIn() {
    return firebaseAuth.currentUser != null;
  }

  Future<void> logout() async {
    await firebaseAuth.signOut();
  }
}

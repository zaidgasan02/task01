import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task01/features/auth/domain/usecases/login_usecase.dart';
import 'package:task01/features/auth/presentation/bloc/auth_event.dart';
import 'package:task01/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;

  AuthBloc(this.loginUseCase) : super(AuthInitial()) {
    on<LoginRequested>(_onLogin);
  }

  Future<void> _onLogin(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await loginUseCase(event.email, event.password);
      emit(AuthAuthenticated());
    } catch (e) {
      emit(AuthError('Login failed'));
    }
  }
}


import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_services.dart';


enum AuthState {
  initial,
  loading,
  authenticated,
  error,
}


class AuthNotifier extends StateNotifier<AuthState> {

  final AuthService authService;

  AuthNotifier(this.authService)
      : super(AuthState.initial);


 
  Future<void> login(
    String email,
    String password,
  ) async {

    state = AuthState.loading;

    try {

      // Call the real Django backend
      await authService.loginUser(
        email: email,
        password: password,
      );

      state = AuthState.authenticated;

    } catch (e) {

      state = AuthState.error;

      // Let the screen handle the actual error message
      rethrow;
    }
  }

  Future<void> register({
    required String firstName,
    required String email,
    required String password,
    required String confirmPassword,
    required String gender,

    String? phoneNumber,
    int? age,
    String? bio,
  }) async {

    state = AuthState.loading;

    try {

      // Send registration information to Django
      await authService.registerUser(

        firstName: firstName,

        email: email,

        password: password,

        confirmPassword: confirmPassword,

        gender: gender,

        phoneNumber: phoneNumber,

        age: age,

        bio: bio,
      );

      

      state = AuthState.initial;

    } catch (e) {

      state = AuthState.error;

      rethrow;
    }
  }


  void logout() {

    state = AuthState.initial;
  }


  void resetState() {

    state = AuthState.initial;
  }
}


final authServiceProvider =
    Provider<AuthService>((ref) {

  return AuthService();
});

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {

  final authService =
      ref.read(authServiceProvider);

  return AuthNotifier(authService);
});

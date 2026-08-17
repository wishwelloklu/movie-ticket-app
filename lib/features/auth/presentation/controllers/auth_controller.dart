import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/features/auth/data/models/user.dart';
import 'package:movie_ticket_booking/features/auth/data/repositories/auth_repository.dart';

final authControllerProvider = StateNotifierProvider<AuthController, User?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});

class AuthController extends StateNotifier<User?> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(_repository.getCurrentUser());

  Future<void> login(String email, String password) async {
    final user = await _repository.login(email, password);
    state = user;
  }

  Future<void> signup(String name, String email, String password) async {
    final user = await _repository.signup(name, email, password);
    state = user;
  }

  Future<void> logout() async {
    await _repository.logout();
    state = null;
  }
}

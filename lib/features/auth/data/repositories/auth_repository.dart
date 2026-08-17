import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_ticket_booking/core/services/storage_service.dart';
import 'package:movie_ticket_booking/features/auth/data/models/user.dart';
import 'package:uuid/uuid.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return AuthRepository(storageService);
});

class AuthRepository {
  final StorageService _storageService;
  static const String _usersKey = 'registered_users';
  static const String _currentUserKey = 'current_user';

  AuthRepository(this._storageService);

  List<User> _getUsers() {
    return _storageService.getList<User>(
      _usersKey,
      (json) => User.fromJson(json),
    );
  }

  Future<void> _saveUsers(List<User> users) async {
    await _storageService.setList<User>(
      _usersKey,
      users,
      (u) => u.toJson(),
    );
  }

  User? getCurrentUser() {
    return _storageService.getObject<User>(
      _currentUserKey,
      (json) => User.fromJson(json),
    );
  }

  Future<void> _saveCurrentUser(User? user) async {
    if (user == null) {
      await _storageService.remove(_currentUserKey);
    } else {
      await _storageService.setObject<User>(
        _currentUserKey,
        user,
        (u) => u.toJson(),
      );
    }
  }

  Future<User> login(String email, String password) async {
    final users = _getUsers();
    try {
      final user = users.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      await _saveCurrentUser(user);
      return user;
    } catch (e) {
      throw Exception('Invalid email or password');
    }
  }

  Future<User> signup(String name, String email, String password) async {
    final users = _getUsers();
    
    // Check if user already exists
    if (users.any((u) => u.email == email)) {
      throw Exception('User with this email already exists');
    }

    final newUser = User(
      id: const Uuid().v4(),
      name: name,
      email: email,
      password: password,
    );

    users.add(newUser);
    await _saveUsers(users);
    await _saveCurrentUser(newUser);
    
    return newUser;
  }

  Future<void> logout() async {
    await _saveCurrentUser(null);
  }
}

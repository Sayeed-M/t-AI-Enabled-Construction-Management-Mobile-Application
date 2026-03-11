import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/domain/user_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Provider definition
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(AuthRepository());
});

class AuthService {
  final AuthRepository _repository;
  UserModel? _currentUser;

  AuthService(this._repository);

  UserModel? get currentUser => _currentUser;

  Future<bool> login(String email, String password) async {
    final user = await _repository.login(email, password);
    if (user != null) {
      _currentUser = user;
      // You might want to persist session here (e.g., save ID to shared_preferences)
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    // Clear session
  }

  Future<void> registerUser(UserModel user) async {
    final box = await Hive.openBox<UserModel>('usersBox');
    await box.add(user);
    // Or add method to Repository: _repository.register(user)
  }

  // Temporary seed for testing if no users exist
  Future<void> seedUsers() async {
    final box = await Hive.openBox<UserModel>('usersBox');

    // Check if Admin exists
    final adminExists =
        box.values.any((u) => u.email == 'admin@builderpop.com');
    if (!adminExists) {
      await box.add(UserModel(
        id: 1,
        name: 'Admin User',
        email: 'admin@builderpop.com',
        role: 'Admin',
        password: 'password',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }

    // Check if Engineer exists
    final engineerExists =
        box.values.any((u) => u.email == 'engineer@builderpop.com');
    if (!engineerExists) {
      await box.add(UserModel(
        id: 2,
        name: 'Engineer User',
        email: 'engineer@builderpop.com',
        role: 'Engineer',
        password: 'password',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }

    // Check if Worker exists
    final workerExists =
        box.values.any((u) => u.email == 'worker@builderpop.com');
    if (!workerExists) {
      await box.add(UserModel(
        id: 3,
        name: 'Worker User',
        email: 'worker@builderpop.com',
        role: 'Worker',
        password: 'password',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }

    // Check if Client exists
    final clientExists =
        box.values.any((u) => u.email == 'client@builderpop.com');
    if (!clientExists) {
      await box.add(UserModel(
        id: 4,
        name: 'Client User',
        email: 'client@builderpop.com',
        role: 'Client',
        password: 'password',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }

    // Check if Demo Admin exists (a@com)
    final demoAdminExists = box.values.any((u) => u.email == 'a@com');
    if (!demoAdminExists) {
      await box.add(UserModel(
        id: 5,
        name: 'Alex Administrator',
        email: 'a@com',
        role: 'Admin',
        password: '123',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }

    // Check if Demo Worker exists (w@com)
    final demoWorkerExists = box.values.any((u) => u.email == 'w@com');
    if (!demoWorkerExists) {
      await box.add(UserModel(
        id: 6,
        name: 'William Worker',
        email: 'w@com',
        role: 'Worker',
        password: '123',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }

    // Check if Demo Engineer exists (e@com)
    final demoEngineerExists = box.values.any((u) => u.email == 'e@com');
    if (!demoEngineerExists) {
      await box.add(UserModel(
        id: 7,
        name: 'Edward Engineer',
        email: 'e@com',
        role: 'Engineer',
        password: '123',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }

    // Check if Demo Client exists (c@mail)
    final demoClientExists = box.values.any((u) => u.email == 'c@mail');
    if (!demoClientExists) {
      await box.add(UserModel(
        id: 8,
        name: 'Charlie Client',
        email: 'c@mail',
        role: 'Client',
        password: '123',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
    }
  }
}

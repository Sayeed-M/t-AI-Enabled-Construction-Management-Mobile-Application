import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/user_model.dart';
import '../../data/auth_repository.dart';

// Ensure AuthRepository is available. Assuming it's simple stateless class.
final authRepositoryProvider = Provider((ref) => AuthRepository());

final authProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    try {
      // Open session box
      final sessionBox = await Hive.openBox('sessionBox');
      final currentUserId = sessionBox.get('currentUserId');

      if (currentUserId != null) {
        // Fetch user from repository or direct Hive box
        final userBox = await Hive.openBox<UserModel>('usersBox');

        // If Model ID is stored as int but hive key might be different, strict search:
        // We use cast to be safe if ID is stored as differnt type
        final userIdInt = currentUserId is int
            ? currentUserId
            : int.tryParse(currentUserId.toString());

        if (userIdInt != null) {
          final foundUser = userBox.values.firstWhere((u) => u.id == userIdInt,
              orElse: () => UserModel(
                  id: 0,
                  name: '',
                  role: '',
                  email: '',
                  password: '',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now()));

          if (foundUser.id != 0) {
            state = AsyncValue.data(foundUser);
            return;
          }
        }
      }
    } catch (e, st) {
      // Log error but don't crash app.
      // If session restore fails, user must login again.
      print('Session restore failed: $e\n$st');
    }

    // Default to null (Not logged in)
    state = const AsyncValue.data(null);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.login(email, password);
      if (user != null) {
        state = AsyncValue.data(user);

        // Persist session
        final sessionBox = await Hive.openBox('sessionBox');
        await sessionBox.put('currentUserId', user.id);
      } else {
        state = AsyncValue.error('Invalid Credentials', StackTrace.current);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.data(null);
    final sessionBox = await Hive.openBox('sessionBox');
    await sessionBox.delete('currentUserId');
  }

  Future<void> updateUser(UserModel updatedUser) async {
    try {
      final box = Hive.box<UserModel>('usersBox');

      // Find key (assuming id is unique)
      final key = box.keys.firstWhere((k) => box.get(k)?.id == updatedUser.id,
          orElse: () => null);

      if (key != null) {
        await box.put(key, updatedUser);
        state = AsyncValue.data(updatedUser);
      }
    } catch (e) {
      // Handle error
    }
  }
}

import 'package:hive/hive.dart';
import '../domain/user_model.dart';

class AuthRepository {
  static const String _boxName = 'usersBox';

  Future<Box<UserModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<UserModel>(_boxName);
    } else {
      return await Hive.openBox<UserModel>(_boxName);
    }
  }

  Future<UserModel?> login(String email, String password) async {
    // For demo/development without generated adapters, access box as dynamic map
    // In production with adapters: final box = await _box;

    // TEMPORARY FALLBACK REMOVED - Using Hive Box
    // Ensure you have registered users in Hive or use Registration logic.

    try {
      final box = await _box;
      final users = box.values;
      try {
        // dynamic check
        return users.firstWhere(
          (user) => user.email == email && user.password == password,
        );
      } catch (e) {
        return null;
      }
    } catch (e) {
      // Box error or adapter missing
      return null;
    }
  }
}

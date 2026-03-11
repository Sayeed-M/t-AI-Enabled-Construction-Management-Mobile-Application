import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/auth/domain/user_model.dart';

final engineerServiceProvider = Provider<EngineerService>((ref) {
  return EngineerService();
});

class EngineerService {
  static const String _userBoxName = 'usersBox';

  Future<Box<UserModel>> get _box async {
    if (Hive.isBoxOpen(_userBoxName)) {
      return Hive.box<UserModel>(_userBoxName);
    } else {
      return await Hive.openBox<UserModel>(_userBoxName);
    }
  }

  Future<List<UserModel>> getAllEngineers() async {
    final box = await _box;
    return box.values
        .where((user) => user.role.toLowerCase() == 'engineer')
        .toList();
  }

  // Could add specialized engineer stats or performance metrics here
}

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final securityServiceProvider = Provider<SecurityService>((ref) {
  return SecurityService();
});

class SecurityService {
  static const String _boxName = 'secureStorageBox';
  // In a real app, retrieve this key from Android Keystore / iOS Keychain using flutter_secure_storage.
  // For this offline demo, we use a hardcoded key or generate one and store it (which defeats the purpose but demoware).
  // 32-byte key for AES-256
  final List<int> _encryptionKey =
      utf8.encode('12345678901234567890123456789012');

  Future<Box> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box(_boxName);
    } else {
      return await Hive.openBox(_boxName,
          encryptionCipher: HiveAesCipher(_encryptionKey));
    }
  }

  Future<void> storeAttributes(String key, String value) async {
    final box = await _box;
    await box.put(key, value);
  }

  Future<String?> getAttribute(String key) async {
    final box = await _box;
    return box.get(key);
  }

  Future<void> clearSecureData() async {
    final box = await _box;
    await box.clear();
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/company/domain/company_model.dart';

final companyServiceProvider = Provider<CompanyService>((ref) {
  return CompanyService();
});

class CompanyService {
  static const String _boxName = 'companyBox';

  Future<Box<CompanyModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<CompanyModel>(_boxName);
    } else {
      return await Hive.openBox<CompanyModel>(_boxName);
    }
  }

  Future<CompanyModel?> getCompany() async {
    final box = await _box;
    if (box.isNotEmpty) {
      return box.getAt(0);
    }
    return null;
  }

  Future<void> saveCompany(CompanyModel company) async {
    final box = await _box;
    await box.clear(); // Ensure only one company exists
    await box.add(company);
  }

  Future<bool> isSetupCompleted() async {
    final company = await getCompany();
    return company?.isSetupCompleted ?? false;
  }
}

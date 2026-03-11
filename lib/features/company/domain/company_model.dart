import 'package:hive/hive.dart';

part 'company_model.g.dart';

@HiveType(typeId: 17) // Changed from 11 to avoid conflict
class CompanyModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String address;

  @HiveField(3)
  final String ownerName;

  @HiveField(4)
  final String email;

  @HiveField(5)
  final String phone;

  @HiveField(6)
  final String? logoPath;

  @HiveField(7)
  final bool isSetupCompleted;

  @HiveField(8)
  final String gstNumber;

  @HiveField(9)
  final String? adminId;

  CompanyModel({
    required this.id,
    required this.name,
    required this.address,
    required this.ownerName,
    required this.email,
    required this.phone,
    this.logoPath,
    this.isSetupCompleted = false,
    this.gstNumber = '',
    this.adminId,
  });

  factory CompanyModel.defaultSetup({required String adminName}) {
    return CompanyModel(
      id: 'main_company',
      name: 'My Construction Company',
      address: 'Not Provided',
      ownerName: adminName,
      email: '',
      phone: '',
      isSetupCompleted: false,
      gstNumber: '',
      adminId: '0', // Default admin ID
    );
  }
}

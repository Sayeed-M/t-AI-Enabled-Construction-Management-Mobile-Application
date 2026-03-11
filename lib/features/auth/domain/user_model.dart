import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String role; // admin, engineer, client, worker

  @HiveField(3)
  final String password;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime updatedAt;

  @HiveField(6)
  final String email;

  @HiveField(7)
  final String? profilePicture;

  @HiveField(8)
  final String? phoneNumber;

  @HiveField(9)
  final int currentPoints;

  @HiveField(10)
  final String companyName;

  @HiveField(11)
  final String? qrCode;

  @HiveField(12)
  final String? companyId;

  UserModel({
    required this.id,
    required this.name,
    required this.role,
    required this.password,
    required this.createdAt,
    required this.updatedAt,
    this.email = '',
    this.profilePicture,
    this.phoneNumber = 'N/A',
    this.currentPoints = 0,
    this.companyName = 'AB Constructions',
    this.qrCode,
    this.companyId,
  });

  UserModel copyWith({
    int? id,
    String? name,
    String? role,
    String? password,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? email,
    String? profilePicture,
    String? phoneNumber,
    int? currentPoints,
    String? companyName,
    String? qrCode,
    String? companyId,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      email: email ?? this.email,
      profilePicture: profilePicture ?? this.profilePicture,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      currentPoints: currentPoints ?? this.currentPoints,
      companyName: companyName ?? this.companyName,
      qrCode: qrCode ?? this.qrCode,
      companyId: companyId ?? this.companyId,
    );
  }
}

import 'package:hive/hive.dart';

part 'material_model.g.dart';

@HiveType(typeId: 5)
class MaterialRequestModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String itemName;

  @HiveField(2)
  final int quantity;

  @HiveField(3)
  final String unit; // Keeping unit for completeness

  @HiveField(4)
  final String status; // Pending, Approved, Rejected

  @HiveField(5)
  final int projectId;

  @HiveField(6)
  final int requesterId; // Changed to int to match UserModel

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final DateTime requiredDate;

  @HiveField(9)
  final String priority;

  @HiveField(10)
  final String description;

  @HiveField(11)
  final DateTime? decisionDate;

  @HiveField(12)
  final int? decidedBy;

  DateTime get requestDate => createdAt;

  MaterialRequestModel({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.status,
    required this.projectId,
    required this.requesterId,
    required this.createdAt,
    required this.requiredDate,
    required this.priority,
    this.description = '',
    this.decisionDate,
    this.decidedBy,
  });

  MaterialRequestModel copyWith({
    int? id,
    String? itemName,
    int? quantity,
    String? unit,
    String? status,
    int? projectId,
    int? requesterId,
    DateTime? createdAt,
    DateTime? requiredDate,
    String? priority,
    String? description,
    DateTime? decisionDate,
    int? decidedBy,
  }) {
    return MaterialRequestModel(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      projectId: projectId ?? this.projectId,
      requesterId: requesterId ?? this.requesterId,
      createdAt: createdAt ?? this.createdAt,
      requiredDate: requiredDate ?? this.requiredDate,
      priority: priority ?? this.priority,
      description: description ?? this.description,
      decisionDate: decisionDate ?? this.decisionDate,
      decidedBy: decidedBy ?? this.decidedBy,
    );
  }
}

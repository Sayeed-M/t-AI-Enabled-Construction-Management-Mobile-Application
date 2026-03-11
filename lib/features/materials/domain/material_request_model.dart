import 'package:hive/hive.dart';

part 'material_request_model.g.dart';

@HiveType(typeId: 8) // Using ID 8 to match potentially existing
class MaterialRequestModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String itemName;

  @HiveField(2)
  final double quantity;

  @HiveField(3)
  final double cost;

  @HiveField(4)
  final String requestedBy;

  @HiveField(5)
  final int projectId;

  @HiveField(6)
  final String reason;

  @HiveField(7)
  final String status; // 'pending', 'approved', 'rejected'

  @HiveField(8)
  final DateTime requestedAt;

  MaterialRequestModel({
    required this.id,
    required this.itemName,
    required this.quantity,
    this.cost = 0.0,
    required this.requestedBy,
    required this.projectId,
    required this.reason,
    this.status = 'pending',
    required this.requestedAt,
  });

  MaterialRequestModel copyWith({
    String? id,
    String? itemName,
    double? quantity,
    double? cost,
    String? requestedBy,
    int? projectId,
    String? reason,
    String? status,
    DateTime? requestedAt,
  }) {
    return MaterialRequestModel(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      cost: cost ?? this.cost,
      requestedBy: requestedBy ?? this.requestedBy,
      projectId: projectId ?? this.projectId,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
    );
  }
}

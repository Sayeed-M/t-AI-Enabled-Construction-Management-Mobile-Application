import 'package:hive/hive.dart';

part 'inventory_model.g.dart';

@HiveType(typeId: 36)
class InventoryModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int projectId;

  @HiveField(2)
  final String materialName;

  @HiveField(3)
  final double qtyReceived;

  @HiveField(4)
  final double qtyUsed;

  @HiveField(5)
  final double remaining;

  InventoryModel({
    required this.id,
    required this.projectId,
    required this.materialName,
    required this.qtyReceived,
    required this.qtyUsed,
    required this.remaining,
  });
}

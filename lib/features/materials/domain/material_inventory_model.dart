import 'package:hive/hive.dart';

part 'material_inventory_model.g.dart';

@HiveType(typeId: 19)
class MaterialInventoryModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String category; // Cement, Steel, Aggregate, etc.

  @HiveField(3)
  final double currentStock;

  @HiveField(4)
  final String unit;

  @HiveField(5)
  final double reorderLevel;

  @HiveField(6)
  final double costPerUnit;

  @HiveField(7)
  final DateTime lastUpdated;

  MaterialInventoryModel({
    required this.id,
    required this.name,
    required this.category,
    required this.currentStock,
    required this.unit,
    required this.reorderLevel,
    required this.costPerUnit,
    required this.lastUpdated,
  });

  MaterialInventoryModel copyWith({
    String? id,
    String? name,
    String? category,
    double? currentStock,
    String? unit,
    double? reorderLevel,
    double? costPerUnit,
    DateTime? lastUpdated,
  }) {
    return MaterialInventoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      currentStock: currentStock ?? this.currentStock,
      unit: unit ?? this.unit,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      costPerUnit: costPerUnit ?? this.costPerUnit,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

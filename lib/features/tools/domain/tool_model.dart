import 'package:hive/hive.dart';

part 'tool_model.g.dart';

@HiveType(typeId: 11)
class ToolModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int totalQuantity;

  @HiveField(3)
  final int availableQuantity;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final String condition; // New, Good, Fair, Damaged

  ToolModel({
    required this.id,
    required this.name,
    required this.totalQuantity,
    required this.availableQuantity,
    required this.description,
    required this.condition,
  });

  ToolModel copyWith({
    String? id,
    String? name,
    int? totalQuantity,
    int? availableQuantity,
    String? description,
    String? condition,
  }) {
    return ToolModel(
      id: id ?? this.id,
      name: name ?? this.name,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      description: description ?? this.description,
      condition: condition ?? this.condition,
    );
  }
}

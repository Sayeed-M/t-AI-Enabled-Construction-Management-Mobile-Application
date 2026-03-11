import 'package:hive/hive.dart';

part 'worker_model.g.dart';

@HiveType(typeId: 21)
class WorkerModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String skillType; // 'Mason', 'Electrician', 'Carpenter', 'Helper'

  @HiveField(3)
  final double dailySalary;

  @HiveField(4)
  final List<String> documents; // Document paths

  @HiveField(5)
  final int? assignedProjectId; // Currently assigned project ID

  @HiveField(6)
  final int points;

  @HiveField(7)
  final String phone;

  WorkerModel({
    required this.id,
    required this.name,
    required this.skillType,
    required this.dailySalary,
    this.documents = const [],
    this.assignedProjectId,
    this.points = 0,
    this.phone = '',
  });

  WorkerModel copyWith({
    String? id,
    String? name,
    String? skillType,
    double? dailySalary,
    List<String>? documents,
    int? assignedProjectId,
    int? points,
    String? phone,
  }) {
    return WorkerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      skillType: skillType ?? this.skillType,
      dailySalary: dailySalary ?? this.dailySalary,
      documents: documents ?? this.documents,
      assignedProjectId: assignedProjectId ?? this.assignedProjectId,
      points: points ?? this.points,
      phone: phone ?? this.phone,
    );
  }
}

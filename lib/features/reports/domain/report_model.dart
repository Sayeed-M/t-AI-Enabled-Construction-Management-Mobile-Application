import 'package:hive/hive.dart';

part 'report_model.g.dart';

@HiveType(typeId: 3)
class ReportModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final int projectId;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final List<String> imagePaths;

  @HiveField(4)
  final double latitude;

  @HiveField(5)
  final double longitude;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final String engineerId;

  @HiveField(8)
  final String location;

  ReportModel({
    required this.id,
    required this.projectId,
    required this.description,
    required this.imagePaths,
    this.latitude = 0.0,
    this.longitude = 0.0,
    required this.createdAt,
    required this.engineerId,
    this.location = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'description': description,
      'imagePaths': imagePaths,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt.toIso8601String(),
      'engineerId': engineerId,
      'location': location,
    };
  }

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'],
      projectId: json['projectId'],
      description: json['description'],
      imagePaths: List<String>.from(json['imagePaths']),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      engineerId: json['engineerId'] ?? '',
      location: json['location'] ?? '',
    );
  }
}

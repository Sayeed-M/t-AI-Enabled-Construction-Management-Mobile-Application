import 'package:hive/hive.dart';

part 'attendance_model.g.dart';

@HiveType(typeId: 23)
class AttendanceModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String workerId;

  @HiveField(2)
  final int? projectId;

  @HiveField(3)
  final DateTime checkIn;

  @HiveField(4)
  final DateTime? checkOut;

  @HiveField(5)
  final double gpsLatitude;

  @HiveField(6)
  final double gpsLongitude;

  AttendanceModel({
    required this.id,
    required this.workerId,
    this.projectId,
    required this.checkIn,
    this.checkOut,
    required this.gpsLatitude,
    required this.gpsLongitude,
  });

  AttendanceModel copyWith({
    int? id,
    String? workerId,
    int? projectId,
    DateTime? checkIn,
    DateTime? checkOut,
    double? gpsLatitude,
    double? gpsLongitude,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      projectId: projectId ?? this.projectId,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      gpsLatitude: gpsLatitude ?? this.gpsLatitude,
      gpsLongitude: gpsLongitude ?? this.gpsLongitude,
    );
  }
}

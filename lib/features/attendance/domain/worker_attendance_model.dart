import 'package:hive/hive.dart';

part 'worker_attendance_model.g.dart';

@HiveType(typeId: 16)
class WorkerAttendanceModel {
  @HiveField(0)
  final String id; // Unique ID (e.g. UUID)

  @HiveField(1)
  final int workerId;

  @HiveField(2)
  final int projectId;

  @HiveField(3)
  final int engineerId;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final DateTime loginTime;

  @HiveField(6)
  final DateTime? logoutTime;

  @HiveField(7)
  final double totalHours; // Calculated on logout

  @HiveField(8)
  final String status; // Present, Absent, Half-Day, Late

  @HiveField(9)
  final double? gpsLatitude;

  @HiveField(10)
  final double? gpsLongitude;

  @HiveField(11)
  final String sessionId; // From QR Code

  WorkerAttendanceModel({
    required this.id,
    required this.workerId,
    required this.projectId,
    required this.engineerId,
    required this.date,
    required this.loginTime,
    this.logoutTime,
    this.totalHours = 0.0,
    required this.status,
    this.gpsLatitude,
    this.gpsLongitude,
    required this.sessionId,
  });

  WorkerAttendanceModel copyWith({
    String? id,
    int? workerId,
    int? projectId,
    int? engineerId,
    DateTime? date,
    DateTime? loginTime,
    DateTime? logoutTime,
    double? totalHours,
    String? status,
    double? gpsLatitude,
    double? gpsLongitude,
    String? sessionId,
  }) {
    return WorkerAttendanceModel(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      projectId: projectId ?? this.projectId,
      engineerId: engineerId ?? this.engineerId,
      date: date ?? this.date,
      loginTime: loginTime ?? this.loginTime,
      logoutTime: logoutTime ?? this.logoutTime,
      totalHours: totalHours ?? this.totalHours,
      status: status ?? this.status,
      gpsLatitude: gpsLatitude ?? this.gpsLatitude,
      gpsLongitude: gpsLongitude ?? this.gpsLongitude,
      sessionId: sessionId ?? this.sessionId,
    );
  }
}

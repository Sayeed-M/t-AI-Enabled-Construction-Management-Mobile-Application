import 'package:hive/hive.dart';

part 'attendance_model.g.dart';

@HiveType(typeId: 26)
class AttendanceModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int workerId;

  @HiveField(2)
  final String projectId; // or int depending on ProjectModel

  @HiveField(3)
  final DateTime checkInTime;

  @HiveField(4)
  final DateTime? checkOutTime;

  @HiveField(5)
  final String location; // GPS coordinates or Site Name

  @HiveField(6)
  final DateTime date; // For easy grouping

  AttendanceModel({
    required this.id,
    required this.workerId,
    required this.projectId,
    required this.checkInTime,
    this.checkOutTime,
    required this.location,
    required this.date,
  });

  bool get isCheckedOut => checkOutTime != null;

  Duration get duration =>
      isCheckedOut ? checkOutTime!.difference(checkInTime) : Duration.zero;
}

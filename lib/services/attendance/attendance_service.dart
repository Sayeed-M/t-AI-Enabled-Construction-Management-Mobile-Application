import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/attendance/domain/attendance_model.dart';

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService();
});

class AttendanceService {
  static const String _boxName = 'attendanceBox';

  Future<Box<AttendanceModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<AttendanceModel>(_boxName);
    } else {
      return await Hive.openBox<AttendanceModel>(_boxName);
    }
  }

  Future<void> clockIn(String workerId, int projectId,
      {double lat = 0.0, double long = 0.0}) async {
    final box = await _box;
    // Check if already clocked in today?
    final attendance = AttendanceModel(
      id: DateTime.now().millisecondsSinceEpoch,
      workerId: workerId,
      projectId: projectId,
      checkIn: DateTime.now(),
      gpsLatitude: lat,
      gpsLongitude: long,
    );
    await box.add(attendance);
  }

  Future<void> clockOut(String workerId) async {
    final box = await _box;
    final today = DateTime.now();
    // Find active session
    final active = box.values.firstWhere(
      (a) =>
          a.workerId == workerId &&
          a.checkOut == null &&
          _isSameDay(a.checkIn, today),
      orElse: () => throw Exception('No active check-in found'),
    );

    // Create new instance with checkOut
    // Assuming we can find the key. If stored in List, need key.
    // Ideally we store ID as key or find key.
    final Map<dynamic, AttendanceModel> map = box.toMap();
    dynamic keyHelper;
    map.forEach((key, value) {
      if (value.id == active.id) {
        keyHelper = key;
      }
    });

    if (keyHelper != null) {
      final updated = active.copyWith(checkOut: DateTime.now());
      await box.put(keyHelper, updated);
    }
  }

  Future<List<AttendanceModel>> getAttendanceForWorker(String workerId) async {
    final box = await _box;
    return box.values.where((a) => a.workerId == workerId).toList();
  }

  Future<List<AttendanceModel>> getAttendanceForProject(int projectId) async {
    final box = await _box;
    return box.values.where((a) => a.projectId == projectId).toList();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}

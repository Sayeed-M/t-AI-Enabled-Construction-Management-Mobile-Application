import 'package:hive_flutter/hive_flutter.dart';
import '../domain/attendance_model.dart';

class AttendanceRepository {
  static const String _boxName = 'attendanceBox';

  Future<Box<AttendanceModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<AttendanceModel>(_boxName);
    } else {
      return await Hive.openBox<AttendanceModel>(_boxName);
    }
  }

  // CREATE
  Future<void> addAttendance(AttendanceModel attendance) async {
    final box = await _box;
    await box.put(attendance.id, attendance);
  }

  // READ
  Future<List<AttendanceModel>> getAllAttendance() async {
    // Fallback if adapter not ready
    if (!Hive.isAdapterRegistered(4)) {
      return [];
    }
    final box = await _box;
    return box.values.toList();
  }

  // UPDATE
  Future<void> updateAttendance(AttendanceModel attendance) async {
    final box = await _box;
    await box.put(attendance.id, attendance);
  }

  // DELETE
  Future<void> deleteAttendance(int id) async {
    final box = await _box;
    await box.delete(id);
  }
}

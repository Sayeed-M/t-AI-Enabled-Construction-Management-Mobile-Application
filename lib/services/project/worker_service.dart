import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/worker/domain/worker_model.dart';
import '../../features/attendance/domain/attendance_model.dart';

final workerServiceProvider = Provider<WorkerService>((ref) {
  return WorkerService();
});

class WorkerService {
  static const String _workerBoxName = 'workersBox';
  static const String _attendanceBoxName = 'attendanceBox';

  Future<Box<WorkerModel>> get _workerBox async {
    if (Hive.isBoxOpen(_workerBoxName)) {
      return Hive.box<WorkerModel>(_workerBoxName);
    } else {
      return await Hive.openBox<WorkerModel>(_workerBoxName);
    }
  }

  Future<Box<AttendanceModel>> get _attendanceBox async {
    if (Hive.isBoxOpen(_attendanceBoxName)) {
      return Hive.box<AttendanceModel>(_attendanceBoxName);
    } else {
      return await Hive.openBox<AttendanceModel>(_attendanceBoxName);
    }
  }

  Future<List<WorkerModel>> getAllWorkers() async {
    final box = await _workerBox;
    return box.values.toList();
  }

  Future<void> addWorker(WorkerModel worker) async {
    final box = await _workerBox;
    await box.add(worker);
  }

  Future<void> recordAttendance(AttendanceModel attendance) async {
    final box = await _attendanceBox;
    await box.add(attendance);
  }
}

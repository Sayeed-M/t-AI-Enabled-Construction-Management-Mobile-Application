import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../domain/attendance_model.dart';
import '../data/attendance_repository.dart';

// REPOSITORY PROVIDER
final attendanceRepositoryProvider = Provider((ref) => AttendanceRepository());

// LIST PROVIDER
final attendanceListProvider = StateNotifierProvider<AttendanceListController,
    AsyncValue<List<AttendanceModel>>>((ref) {
  return AttendanceListController(ref.watch(attendanceRepositoryProvider));
});

class AttendanceListController
    extends StateNotifier<AsyncValue<List<AttendanceModel>>> {
  final AttendanceRepository _repository;

  AttendanceListController(this._repository)
      : super(const AsyncValue.loading()) {
    loadAttendance();
  }

  Future<void> loadAttendance() async {
    try {
      final list = await _repository.getAllAttendance();
      // Sort: Newest first
      list.sort((a, b) => b.checkIn.compareTo(a.checkIn));
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markCheckIn(String workerId) async {
    try {
      // 1. Get GPS
      Position position = await _determinePosition();

      // 2. Create Model
      final newId = DateTime.now().millisecondsSinceEpoch;
      final attendance = AttendanceModel(
        id: newId,
        workerId: workerId,
        projectId: 1, // Placeholder project ID
        checkIn: DateTime.now(),
        gpsLatitude: position.latitude,
        gpsLongitude: position.longitude,
      );

      // 3. Save
      await _repository.addAttendance(attendance);
      await loadAttendance();
    } catch (e) {
      rethrow; // Rethrow to let UI handle it
    }
  }

  Future<void> markCheckOut(AttendanceModel attendance) async {
    try {
      final updated = attendance.copyWith(
        checkOut: DateTime.now(),
      );
      await _repository.updateAttendance(updated);
      await loadAttendance();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteRecord(int id) async {
    try {
      await _repository.deleteAttendance(id);
      await loadAttendance();
    } catch (e) {
      rethrow;
    }
  }

  // Geolocation Helper
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition();
  }
}

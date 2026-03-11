import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../domain/worker_attendance_model.dart';
import '../../timer/domain/worker_timer_model.dart';

class WorkerQRScanScreen extends ConsumerStatefulWidget {
  const WorkerQRScanScreen({super.key});

  @override
  ConsumerState<WorkerQRScanScreen> createState() => _WorkerQRScanScreenState();
}

class _WorkerQRScanScreenState extends ConsumerState<WorkerQRScanScreen> {
  bool _isProcessing = false;
  Position? _userPosition;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Location services are disabled. Please enable them.')));
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permissions are denied')));
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Location permissions are permanently denied, we cannot request permissions.')));
      }
      return;
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    try {
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _userPosition = pos;
      });
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  Future<void> _handleScan(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final List<Barcode> barcodes = capture.barcodes;

    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        final String code = barcode.rawValue!;

        // Validate Format: "ConstructorMan:SessionID:EngineerID:ProjectID:Timestamp"
        if (code.startsWith("ConstructorMan:")) {
          setState(() => _isProcessing = true);
          await _processAttendance(code);
          return; // Stop after first valid code
        }
      }
    }
  }

  Future<void> _processAttendance(String qrData) async {
    try {
      final parts = qrData.split(':');
      if (parts.length < 5) throw "Invalid QR Format";

      // final sessionId = parts[1];
      final engineerId = int.tryParse(parts[2]) ?? 0;
      final projectId = int.tryParse(parts[3]) ?? 0;
      // final timestamp = DateTime.parse(parts[4]);

      // Check validity (e.g., timestamp < 10 mins old)
      // For demo, we skip huge validation.

      final user = ref.read(authProvider).value;
      if (user == null) throw "User not logged in";

      // 1. Record Attendance
      final attendanceBox =
          await Hive.openBox<WorkerAttendanceModel>('workerAttendanceBox');
      final today = DateTime.now();

      // Check if already checked in today for this project
      final alreadyCheckedIn = attendanceBox.values.any((a) =>
          a.workerId == user.id &&
          a.projectId == projectId &&
          a.date.year == today.year &&
          a.date.month == today.month &&
          a.date.day == today.day &&
          a.logoutTime == null);

      if (alreadyCheckedIn) {
        throw "You are already checked in for today!";
      }

      final newRecord = WorkerAttendanceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple ID
        workerId: user.id,
        projectId: projectId,
        engineerId: engineerId,
        date: today,
        loginTime: today,
        status: 'Present',
        sessionId: parts[1],
        gpsLatitude: _userPosition?.latitude ?? 0.0,
        gpsLongitude: _userPosition?.longitude ?? 0.0,
      );

      await attendanceBox.add(newRecord);

      // 2. Start Work Timer
      final timerBox = await Hive.openBox<WorkerTimerModel>('workerTimerBox');
      // Clear old timers for this worker
      // final oldTimers =
      //    timerBox.values.where((t) => t.workerId == user.id && t.isRunning);
      // for (var t in oldTimers) {
      //   // Stop them or mark as invalid? For now, we assume one active job.
      //   // In real app, we might auto-close them.
      // }

      await timerBox.add(WorkerTimerModel(
        id: newRecord.id,
        workerId: user.id,
        projectId: projectId,
        startTime: today,
        lastUpdated: today,
        isRunning: true,
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Attendance Marked! Timer Started.")));
        Navigator.pop(context); // Go back to dashboard
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
        setState(() => _isProcessing = false); // Allow retry
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Engineer QR')),
      body: MobileScanner(
        onDetect: _handleScan,
      ),
    );
  }
}

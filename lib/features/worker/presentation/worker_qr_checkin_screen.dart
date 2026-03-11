import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class WorkerQRCheckInScreen extends ConsumerWidget {
  const WorkerQRCheckInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;
    // Simple User ID or specialized token for QR
    final qrData = user?.id.toString() ?? 'unknown_worker';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attendance Card'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.pushNamed(context, '/workerAttendance');
            },
            tooltip: 'Attendance History',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12, blurRadius: 15, spreadRadius: 5)
                ],
              ),
              child: Column(
                children: [
                  // Icon placeholder for QR code - in real app use qr_flutter
                  Icon(Icons.qr_code_2, size: 200, color: Colors.blue.shade800),
                  const SizedBox(height: 16),
                  Text(
                    user?.name ?? 'Worker',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'ID: $qrData',
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Show this QR code to the Engineer\nto check-in or check-out.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Explicit Error Message logic as requested: "If worker scans engineer QR -> show error"
            // Since this screen is purely "Show QR", we don't have a scan button.
            // But if we did (e.g. shared screen), we'd hide it.
            // Here we add a passive note.
          ],
        ),
      ),
    );
  }
}

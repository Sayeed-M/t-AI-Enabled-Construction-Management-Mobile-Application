import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EngineerQRGenScreen extends ConsumerStatefulWidget {
  const EngineerQRGenScreen({super.key});

  @override
  ConsumerState<EngineerQRGenScreen> createState() =>
      _EngineerQRGenScreenState();
}

class _EngineerQRGenScreenState extends ConsumerState<EngineerQRGenScreen> {
  String? _qrData;
  String _sessionId = '';

  @override
  void initState() {
    super.initState();
    _generateSession();
  }

  void _generateSession() {
    // Generate a secure session ID
    _sessionId = const Uuid().v4();
    final user = ref.read(authProvider).value;

    if (user == null) return;

    // QR Format: "ConstructorMan:SessionID:EngineerID:ProjectID:Timestamp"
    // Assuming Project ID is available or selected. For now using a mock Project ID 101.
    const projectId = 101;

    setState(() {
      _qrData =
          "ConstructorMan:$_sessionId:${user.id}:$projectId:${DateTime.now().toIso8601String()}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generate Attendance QR')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Show this QR to workers',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Workers must scan this code to mark attendance.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              if (_qrData != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: QrImageView(
                    data: _qrData!,
                    version: QrVersions.auto,
                    size: 250.0,
                  ),
                )
              else
                const CircularProgressIndicator(),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _generateSession,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Session'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Session ID refreshes automatically for security.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

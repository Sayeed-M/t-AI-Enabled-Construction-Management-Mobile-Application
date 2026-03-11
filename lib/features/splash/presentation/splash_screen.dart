import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/local_storage/local_storage_service.dart';
import '../../../core/language/language_controller.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../auth/domain/user_model.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  String _status = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      setState(() => _status = 'Initializing App...');
      await Future.delayed(
          const Duration(milliseconds: 500)); // Min splash time

      setState(() => _status = 'Loading Database...');

      // Add timeout to prevent infinite hang
      await LocalStorageService.instance.init().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw 'Database initialization timed out. Please restart.';
        },
      );

      // Load Language Preference now that DB is ready
      if (mounted) {
        ref.read(languageProvider.notifier).loadLocale();
      }

      setState(() => _status = 'Checking User Session...');
      if (!mounted) return;

      // Small delay for UX to let user read status
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        // Check Session
        try {
          final sessionBox = await Hive.openBox('sessionBox');
          final currentUserId = sessionBox.get('currentUserId');

          if (currentUserId != null) {
            final userBox = await Hive.openBox<UserModel>('usersBox');
            // Handle case where user might be deleted but session remains
            final user = userBox.values.firstWhere((u) => u.id == currentUserId,
                orElse: () => UserModel(
                    id: 0,
                    name: 'Unknown',
                    email: '',
                    password: '',
                    role: 'guest',
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now()));

            if (user.id != 0) {
              String route;
              switch (user.role.toLowerCase()) {
                case 'admin':
                  route = '/adminDashboard';
                  break;
                case 'engineer':
                  route = '/engineerDashboard';
                  break;
                case 'worker':
                  route = '/workerDashboard';
                  break;
                case 'client':
                  route = '/clientDashboard';
                  break;
                default:
                  route = '/login';
              }
              Navigator.pushReplacementNamed(context, route);
              return;
            }
          }
        } catch (e) {
          debugPrint('Splash Session Check Error: $e');
        }

        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _status = 'Error: $e\nTap to retry');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 80, color: Color(0xFFFF9800)),
            const SizedBox(height: 24),
            Text(
              'Constructor Man',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
            ),
            const SizedBox(height: 48),
            if (_status.contains('Error'))
              GestureDetector(
                onTap: _initializeApp,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
            else ...[
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.orange.withValues(alpha: 0.2),
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _status,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class RoleGuard extends ConsumerWidget {
  final Widget child;
  final List<String> allowedRoles;

  const RoleGuard({
    super.key,
    required this.child,
    required this.allowedRoles,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch auth state - assuming value is User?
    final authState = ref.watch(authProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          // Not logged in
          return const Scaffold(
            body: Center(child: Text('Please log in to access this page.')),
          );
        }

        final userRole = user.role.toLowerCase();
        final normalizedAllowed =
            allowedRoles.map((r) => r.toLowerCase()).toList();

        if (normalizedAllowed.contains(userRole)) {
          return child;
        } else {
          // Access Denied
          return Scaffold(
            appBar: AppBar(title: const Text('Access Denied')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_person, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Access Denied for role: ${user.role}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('You do not have permission to view this page.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Redirect to their dashboard based on role
                      String dashboard = '/login';
                      if (userRole == 'admin') {
                        dashboard = '/adminDashboard';
                      } else if (userRole == 'engineer') {
                        dashboard = '/engineerDashboard';
                      } else if (userRole == 'worker') {
                        dashboard = '/workerDashboard';
                      } else if (userRole == 'client') {
                        dashboard = '/clientDashboard';
                      }

                      Navigator.pushNamedAndRemoveUntil(
                          context, dashboard, (route) => false);
                    },
                    child: const Text('Go to Dashboard'),
                  )
                ],
              ),
            ),
          );
        }
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Auth Error: $e'))),
    );
  }
}

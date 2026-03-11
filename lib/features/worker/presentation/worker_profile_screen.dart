import 'package:flutter/material.dart';
import '../../profile/presentation/profile_page.dart';

// Since ProfilePage is generic and role-aware, we can reuse it directly
// But if specific worker stats are needed in profile, we can wrap it or extend it.
// For now, based on requirements, the generic ProfileScreen (which has role, language, edit, logout) covers it.
// However, the prompt asked for "WorkerProfileScreen". I will create it as a wrapper.

class WorkerProfileScreen extends StatelessWidget {
  const WorkerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Reuse the robust ProfilePage we already built
    return const ProfilePage();
  }
}

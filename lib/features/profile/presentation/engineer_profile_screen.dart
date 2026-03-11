import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile_page.dart';

class EngineerProfileScreen extends ConsumerWidget {
  const EngineerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reusing the robust ProfilePage which handles data fetching and editing.
    // Wrapped in SafeArea or Scaffolding if needed, but ProfilePage returns a Scaffold.
    return const ProfilePage();
  }
}

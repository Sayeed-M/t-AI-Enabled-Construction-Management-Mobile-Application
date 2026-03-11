import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/language/language_controller.dart';

class BottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch state to trigger rebuilds
    ref.watch(languageProvider);
    final lang = ref.read(languageProvider.notifier);

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home),
          label: lang.translate('home'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.business_outlined),
          selectedIcon: const Icon(Icons.business),
          label: lang.translate('projects'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.task_outlined),
          selectedIcon: const Icon(Icons.task),
          label: lang.translate('tasks'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: lang.translate('profile'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/language/language_controller.dart';

class GreetingTextWidget extends ConsumerWidget {
  final String userName;

  const GreetingTextWidget({super.key, required this.userName});

  String _getGreetingKey() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'good_morning';
    } else if (hour >= 12 && hour < 17) {
      return 'good_afternoon';
    } else {
      return 'good_evening';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider.notifier);
    final greetingKey = _getGreetingKey();

    return Column(
      children: [
        Text(
          lang.translate(greetingKey),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        Text(
          'Hello, $userName', // Name traditionally kept as is
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

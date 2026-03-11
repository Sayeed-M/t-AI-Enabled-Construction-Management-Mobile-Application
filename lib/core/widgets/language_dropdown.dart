import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../language/language_controller.dart';

class LanguageDropdown extends ConsumerWidget {
  final bool isWhite;

  const LanguageDropdown({super.key, this.isWhite = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: lang.languageCode,
        icon: Icon(Icons.language, color: isWhite ? Colors.white : Colors.grey),
        dropdownColor: isWhite ? Colors.blue.shade700 : Colors.white,
        style: TextStyle(
          color: isWhite ? Colors.white : Colors.black87,
          fontSize: 14,
        ),
        onChanged: (String? newValue) {
          if (newValue != null) {
            ref.read(languageProvider.notifier).setLanguage(newValue);
          }
        },
        items: const [
          DropdownMenuItem(value: 'en', child: Text('English')),
          DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
          DropdownMenuItem(value: 'kn', child: Text('ಕನ್ನಡ')),
        ],
      ),
    );
  }
}

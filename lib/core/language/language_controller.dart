import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Language Controller to manage app locale state and translations
class LanguageController extends StateNotifier<Locale> {
  LanguageController() : super(const Locale('en')) {
    // defer loading until DB is initialized
  }

  /// Load saved locale from Hive checks if box is available
  Future<void> loadLocale() async {
    try {
      if (!Hive.isBoxOpen('settingsBox')) return;
      final box = Hive.box('settingsBox');
      final String? languageCode = box.get('language_code');
      if (languageCode != null) {
        state = Locale(languageCode);
      }
    } catch (e) {
      debugPrint('Error loading locale: $e');
    }
  }

  /// Change language and save preference
  Future<void> setLanguage(String languageCode) async {
    state = Locale(languageCode);
    final box = Hive.box('settingsBox');
    await box.put('language_code', languageCode);
  }

  /// Translation Map
  static const Map<String, Map<String, String>> _translations = {
    // Greetings
    'hello': {'en': 'Hello', 'hi': 'नमस्ते', 'kn': 'ನಮಸ್ಕಾರ'},
    'good_morning': {'en': 'Good Morning', 'hi': 'सुप्रभात', 'kn': 'ಶುಭೋದಯ'},
    'good_afternoon': {
      'en': 'Good Afternoon',
      'hi': 'शुभ दोपहर',
      'kn': 'ಶುಭ ಮಧ್ಯಾಹ್ನ'
    },
    'good_evening': {
      'en': 'Good Evening',
      'hi': 'शुभ संध्या',
      'kn': 'ಶುಭ ಸಂಜೆ'
    },

    // UI Elements
    'profile': {'en': 'Profile', 'hi': 'प्रोफाइल', 'kn': 'ಪ್ರೊಫೈಲ್'},
    'language': {'en': 'Language', 'hi': 'भाषा', 'kn': 'ಭಾಷೆ'},
    'logout': {'en': 'Logout', 'hi': 'लॉग आउट', 'kn': 'ಲಾಗ್ ಔಟ್'},
    'edit_profile': {
      'en': 'Edit Profile',
      'hi': 'प्रोफाइल संपादित करें',
      'kn': 'ಪ್ರೊಫೈಲ್ ಸಂಪಾದಿಸಿ'
    },
    'save_changes': {
      'en': 'Save Changes',
      'hi': 'परिवर्तन सहेजें',
      'kn': 'ಬದಲಾವಣೆಗಳನ್ನು ಉಳಿಸಿ'
    },
    'cancel': {'en': 'Cancel', 'hi': 'रद्द करें', 'kn': 'ರದ್ದುಮಾಡಿ'},

    // Roles
    'admin': {'en': 'Admin', 'hi': 'व्यवस्थापक', 'kn': 'ಆಡಳಿತಗಾರ'},
    'engineer': {'en': 'Engineer', 'hi': 'अभियंता', 'kn': 'ಎಂಜಿನಿಯರ್'},
    'worker': {'en': 'Worker', 'hi': 'कार्यकर्ता', 'kn': 'ಕೆಲಸಗಾರ'},
    'client': {'en': 'Client', 'hi': 'ग्राहक', 'kn': 'ಗ್ರಾಹಕ'},

    // Navigation / Titles
    'home': {'en': 'Home', 'hi': 'गृह', 'kn': 'ಮನೆ'},
    'projects': {'en': 'Projects', 'hi': 'परियोजनाएं', 'kn': 'ಯೋಜನೆಗಳು'},
    'tasks': {'en': 'Tasks', 'hi': 'कार्य', 'kn': 'ಕಾರ್ಯಗಳು'},
    'dashboard': {'en': 'Dashboard', 'hi': 'डैशबोर्ड', 'kn': 'ಡ್ಯಾಶ್‌ಬೋರ್ಡ್'},
    'settings': {'en': 'Settings', 'hi': 'सेटिंग्स', 'kn': 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು'},
    'reports': {'en': 'Reports', 'hi': 'रिपोर्ट', 'kn': 'ವರದಿಗಳು'},
    'approvals': {'en': 'Approvals', 'hi': 'अनुमोदन', 'kn': 'ಅನುಮೋದನೆಗಳು'},
    'files': {'en': 'Files', 'hi': 'फ़ाइलें', 'kn': 'ಕಡತಗಳು'},
    'attendance': {'en': 'Attendance', 'hi': 'उपस्थिति', 'kn': 'ಹಾಜರಾತಿ'},
    'manage_users': {
      'en': 'Manage Users',
      'hi': 'उपयोगकर्ताओं का प्रबंधन',
      'kn': 'ಬಳಕೆದಾರರನ್ನು ನಿರ್ವಹಿಸಿ'
    },
    'site_reports': {
      'en': 'Site Reports',
      'hi': 'साइट रिपोर्ट',
      'kn': 'ಸೈಟ್ ವರದಿಗಳು'
    },
    'material_request': {
      'en': 'Material Request',
      'hi': 'सामग्री अनुरोध',
      'kn': 'ವಸ್ತು ವಿನಂತಿ'
    },
    'issues': {'en': 'Issues', 'hi': 'मुद्दे', 'kn': 'ಸಮಸ್ಯೆಗಳು'},
    'safety_checklist': {
      'en': 'Safety Checklist',
      'hi': 'सुरक्षा जांच सूची',
      'kn': 'ಸುರಕ್ಷತಾ ಪರಿಶೀಲನಾಪಟ್ಟಿ'
    },
  };

  /// Get translation for a key
  String translate(String key) {
    if (!_translations.containsKey(key)) return key;
    return _translations[key]![state.languageCode] ?? key;
  }
}

/// Provider for LanguageController
final languageProvider =
    StateNotifierProvider<LanguageController, Locale>((ref) {
  return LanguageController();
});

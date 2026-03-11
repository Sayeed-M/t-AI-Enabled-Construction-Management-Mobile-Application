import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class WorkerSafetyChecklistScreen extends ConsumerStatefulWidget {
  const WorkerSafetyChecklistScreen({super.key});

  @override
  ConsumerState<WorkerSafetyChecklistScreen> createState() =>
      _WorkerSafetyChecklistScreenState();
}

class _WorkerSafetyChecklistScreenState
    extends ConsumerState<WorkerSafetyChecklistScreen> {
  final Map<String, bool> _checklist = {
    'I am wearing my Helmet': false,
    'I am wearing Safety Shoes': false,
    'I have my ID Card': false,
    'I am feeling healthy to work': false,
    'I understand the site hazards': false,
  };
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _checkDailySubmission();
  }

  String _getSafetyKey(int userId) {
    final today = DateFormat('yyyyMMdd').format(DateTime.now());
    return 'safety_${today}_$userId';
  }

  Future<void> _checkDailySubmission() async {
    final user = ref.read(authProvider).value;
    if (user == null) return;

    final box = Hive.box('safetyBox');
    final submitted = box.get(_getSafetyKey(user.id), defaultValue: false);

    if (mounted) {
      setState(() {
        _submitted = submitted;
      });
    }
  }

  Future<void> _submitSafetyCheck() async {
    if (_checklist.values.contains(false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please acknowledge all safety checks to proceed.')),
      );
      return;
    }

    final user = ref.read(authProvider).value;
    if (user != null) {
      final box = Hive.box('safetyBox');
      await box.put(_getSafetyKey(user.id), true);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Safety Checklist Submitted! You are safe to work.')),
      );
      setState(() {
        _submitted = true;
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return Scaffold(
        appBar: AppBar(title: const Text('Safety Guidelines')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 80),
              SizedBox(height: 16),
              Text('You are cleared for work today!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Safety Check')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Colors.orange, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Safety First!',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(
                          'Date: ${DateFormat('MMM d, yyyy').format(DateTime.now())}',
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Personal Protective Equipment (PPE)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
                'Please verify you have the following gear before starting work:'),
            const SizedBox(height: 16),
            ..._checklist.keys.map((key) {
              return CheckboxListTile(
                title: Text(key),
                value: _checklist[key],
                onChanged: (val) {
                  setState(() {
                    _checklist[key] = val ?? false;
                  });
                },
                activeColor: Colors.green,
                contentPadding: EdgeInsets.zero,
              );
            }),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            const Text('Emergency Contacts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.medical_services)),
              title: const Text('Site Medic'),
              subtitle: const Text('+91 98765 43210'),
              onTap: () {},
            ),
            ListTile(
              leading:
                  const CircleAvatar(child: Icon(Icons.admin_panel_settings)),
              title: const Text('Safety Officer'),
              subtitle: const Text('+91 98765 43211'),
              onTap: () {},
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submitSafetyCheck,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _checklist.values.contains(false)
                      ? Colors.grey
                      : Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('I Acknowledge & Start Work',
                    style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

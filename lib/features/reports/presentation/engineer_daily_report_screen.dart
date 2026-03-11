import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;
import '../../../../core/theme/app_theme.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../domain/report_model.dart';

class EngineerDailyReportScreen extends ConsumerStatefulWidget {
  const EngineerDailyReportScreen({super.key});

  @override
  ConsumerState<EngineerDailyReportScreen> createState() =>
      _EngineerDailyReportScreenState();
}

class _EngineerDailyReportScreenState
    extends ConsumerState<EngineerDailyReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final List<String> _imagePaths = [];
  final List<Map<String, String>> _materialUsageEntries = [];
  bool _isLoading = false;
  String? _location;

  void _addMaterialEntry() {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final unitCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Material Usage'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Material Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: unitCtrl,
              decoration:
                  const InputDecoration(labelText: 'Unit (Ton, Bags, etc)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && qtyCtrl.text.isNotEmpty) {
                setState(() {
                  _materialUsageEntries.add({
                    'name': nameCtrl.text,
                    'quantity': qtyCtrl.text,
                    'unit': unitCtrl.text.isEmpty ? 'Unit' : unitCtrl.text,
                  });
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);

      if (image != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${path.basename(image.path)}';

        // Simulating caching/saving locally
        // In web/certain envs File(image.path) might need Bytes usage
        final savedImage =
            await File(image.path).copy('${appDir.path}/$fileName');

        setState(() {
          _imagePaths.add(savedImage.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _getLocation() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _location = '12.9716° N, 77.5946° E';
      _isLoading = false;
    });
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imagePaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one photo')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final reportBox = await Hive.openBox<ReportModel>('reportsBox');

      final userAsync = ref.read(authProvider);
      final currentUser = userAsync.value;

      if (currentUser == null) {
        throw Exception("You must be logged in to submit a report.");
      }

      final newReport = ReportModel(
        id: DateTime.now().millisecondsSinceEpoch,
        projectId: 1, // Default to 1 or passed via args
        engineerId: currentUser.id.toString(),
        description: _descriptionController.text,
        imagePaths: _imagePaths,
        location: _location ?? 'No Location',
        createdAt: DateTime.now(),
      );

      await reportBox.put(newReport.id, newReport);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report submitted successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting report: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Site Report')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Site Notes / Progress Description',
                alignLabelWithHint: true,
                hintText: 'Describe today\'s activities...',
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Please enter description' : null,
            ),
            const SizedBox(height: 24),
            Text('Site Photos', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _imagePaths.length + 1,
              itemBuilder: (context, index) {
                if (index == _imagePaths.length) {
                  return InkWell(
                    onTap: () => _pickImage(ImageSource.camera),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[400]!),
                      ),
                      child: const Icon(Icons.add_a_photo, color: Colors.grey),
                    ),
                  );
                }
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(_imagePaths[index]),
                          fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () =>
                            setState(() => _imagePaths.removeAt(index)),
                        child: const CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.red,
                          child:
                              Icon(Icons.close, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Text('Material Usage Today',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ..._materialUsageEntries.asMap().entries.map((entry) {
              final index = entry.key;
              final material = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(material['name'] ?? ''),
                  subtitle: Text(
                      'Quantity: ${material['quantity']} ${material['unit']}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () =>
                        setState(() => _materialUsageEntries.removeAt(index)),
                  ),
                ),
              );
            }),
            OutlinedButton.icon(
              onPressed: _addMaterialEntry,
              icon: const Icon(Icons.add),
              label: const Text('Add Material'),
            ),
            const SizedBox(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.location_on, color: AppTheme.primaryOrange),
              title: Text(_location ?? 'Location not captured'),
              trailing: TextButton.icon(
                onPressed: _getLocation,
                icon: const Icon(Icons.my_location),
                label: const Text('Capture GPS'),
              ),
            ),
            const Divider(),
            const SizedBox(height: 32),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitReport,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('SUBMIT REPORT'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

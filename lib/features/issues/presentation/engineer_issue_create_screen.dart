import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;

import '../domain/issue_model.dart';
import '../../auth/domain/user_model.dart';
import '../../../../core/widgets/priority_tag.dart';

class EngineerIssueCreateScreen extends StatefulWidget {
  const EngineerIssueCreateScreen({super.key});

  @override
  State<EngineerIssueCreateScreen> createState() =>
      _EngineerIssueCreateScreenState();
}

class _EngineerIssueCreateScreenState extends State<EngineerIssueCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<String> _imagePaths = [];
  String _priority = 'Medium';
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);

      if (image != null) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${path.basename(image.path)}';
        final savedImage =
            await File(image.path).copy('${appDir.path}/$fileName');

        setState(() => _imagePaths.add(savedImage.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _submitIssue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final issueBox = await Hive.openBox<IssueModel>('issuesBox');

      final userBox = Hive.box<UserModel>('usersBox');
      final currentUser = userBox.values.firstWhere(
        (u) => u.role == 'Engineer',
        orElse: () => userBox.values.first,
      );

      final newIssue = IssueModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        projectId: 1, // Default project for now
        reporterId: currentUser.id.toString(),
        priority: _priority,
        status: 'Open',
        imagePaths: _imagePaths,
        createdAt: DateTime.now(),
        location: '12.9716, 77.5946',
      );

      await issueBox.put(newIssue.id, newIssue);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Issue reported successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report New Issue')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Issue Title'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
              ),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              key: ValueKey(_priority),
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: ['Low', 'Medium', 'High', 'Critical'].map((p) {
                return DropdownMenuItem(
                    value: p,
                    child: Row(
                      children: [
                        PriorityTag(priority: p),
                        const SizedBox(width: 8),
                      ],
                    ));
              }).toList(),
              onChanged: (val) => setState(() => _priority = val!),
            ),
            const SizedBox(height: 24),
            Text('Photos', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _imagePaths.length + 1,
                itemBuilder: (context, index) {
                  if (index == _imagePaths.length) {
                    return InkWell(
                      onTap: () => _pickImage(ImageSource.camera),
                      child: Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.camera_alt),
                      ),
                    );
                  }
                  return Stack(
                    children: [
                      Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: FileImage(File(_imagePaths[index])),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 0,
                        child: InkWell(
                          onTap: () =>
                              setState(() => _imagePaths.removeAt(index)),
                          child: const Icon(Icons.cancel, color: Colors.red),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitIssue,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('SUBMIT ISSUE'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

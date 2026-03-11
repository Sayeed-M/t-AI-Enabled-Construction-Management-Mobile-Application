import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../domain/project_model.dart';
import 'assign_team_screen.dart';
import '../../auth/domain/user_model.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  final List<String> _selectedDocs = [];
  int? _selectedClientId;

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: true,
    );

    if (result != null) {
      setState(() {
        _selectedDocs.addAll(result.paths.whereType<String>());
      });
    }
  }

  Future<void> _createProject() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Start and End dates')),
      );
      return;
    }

    final box = Hive.box<ProjectModel>('projectsBox');

    // Generate simple ID (increment)
    // In real app use UUID or backend ID
    final newId = box.isEmpty ? 1 : (box.values.last.id + 1);

    final newProject = ProjectModel(
      id: newId,
      title: _titleCtrl.text,
      description: _descriptionCtrl.text,
      location: _locationCtrl.text,
      budget: double.tryParse(_budgetCtrl.text) ?? 0.0,
      progress: 0.0,
      status: 'pending',
      taskIds: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      startDate: _startDate,
      endDate: _endDate,
      documents: _selectedDocs,
      clientId: _selectedClientId,
    );

    // Save
    await box.add(newProject);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Project Created! Moving to Team Assignment...')),
      );

      // Navigate to AssignTeamScreen with the new project
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => AssignTeamScreen(project: newProject)),
      );
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fetch clients
    final userBox = Hive.box<UserModel>('usersBox');
    final clients =
        userBox.values.where((u) => u.role.toLowerCase() == 'client').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Create New Project')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Project Name',
                controller: _titleCtrl,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Location',
                controller: _locationCtrl,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  labelText: 'Select Client',
                  border: OutlineInputBorder(),
                ),
                initialValue: _selectedClientId,
                items: clients
                    .map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.name} (${c.phoneNumber})'),
                        ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedClientId = val),
                validator: (val) =>
                    val == null ? 'Please select a client' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Total Budget (₹)',
                controller: _budgetCtrl,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _selectDate(context, true),
                      child: Text(_startDate == null
                          ? 'Select Start Date'
                          : 'Start: ${_startDate!.toLocal().toString().split(' ')[0]}'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _selectDate(context, false),
                      child: Text(_endDate == null
                          ? 'Select End Date'
                          : 'End: ${_endDate!.toLocal().toString().split(' ')[0]}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Description',
                controller: _descriptionCtrl,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              const Text('Documents (Blueprints, BOQ, Legal)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (_selectedDocs.isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: _selectedDocs
                      .map((d) => Chip(
                          label: Text(d
                              .split(RegExp(r'[/\\]'))
                              .last), // Show filename only
                          onDeleted: () =>
                              setState(() => _selectedDocs.remove(d))))
                      .toList(),
                ),
              OutlinedButton.icon(
                onPressed: _pickDocument,
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Document'),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Create Project & Assign Engineers',
                onPressed: _createProject,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

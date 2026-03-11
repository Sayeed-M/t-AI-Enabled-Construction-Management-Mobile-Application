import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../tasks/domain/task_model.dart';
import '../../tools/domain/tool_request_model.dart';
import '../../auth/domain/user_model.dart';
import '../../worker/domain/points_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class WorkerTaskDetailScreen extends ConsumerStatefulWidget {
  final TaskModel task;
  const WorkerTaskDetailScreen({super.key, required this.task});

  @override
  ConsumerState<WorkerTaskDetailScreen> createState() =>
      _WorkerTaskDetailScreenState();
}

class _WorkerTaskDetailScreenState
    extends ConsumerState<WorkerTaskDetailScreen> {
  late TaskModel _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  void _startTask() async {
    final box = Hive.box<TaskModel>('tasksBox');
    final updatedTask =
        _task.copyWith(status: 'in_progress', updatedAt: DateTime.now());

    final key = box.keys
        .firstWhere((k) => box.get(k)?.id == _task.id, orElse: () => null);
    if (key != null) {
      await box.put(key, updatedTask);
      setState(() => _task = updatedTask);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Task Started!')));
      }
    }
  }

  void _requestTool() {
    final toolController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Tool'),
        content: TextField(
          controller: toolController,
          decoration: const InputDecoration(hintText: 'e.g. Concrete Cutter'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (toolController.text.isNotEmpty) {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);

                final userAsync = ref.read(authProvider);
                final currentUser = userAsync.value;
                if (currentUser == null) return;

                final toolBox = Hive.box<ToolRequestModel>('toolRequestsBox');
                // No need for userBox fallback if we trust auth

                final newRequest = ToolRequestModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  toolName: toolController.text,
                  workerId: currentUser.id.toString(),
                  workerName: currentUser.name,
                  projectId: _task.projectId,
                  reason: 'For task: ${_task.title}',
                  status: 'pending',
                  requestedAt: DateTime.now(),
                );

                await toolBox.add(newRequest);
                if (!mounted) return;
                navigator.pop();
                messenger.showSnackBar(
                    const SnackBar(content: Text('Tool Request Sent!')));
              }
            },
            child: const Text('Request'),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadProgress() async {
    // Simulating Image Picker
    final box = Hive.box<TaskModel>('tasksBox');
    final newPhotos = List<String>.from(_task.progressPhotos)
      ..add('assets/images/mock_site_photo.jpg');
    final updatedTask =
        _task.copyWith(progressPhotos: newPhotos, updatedAt: DateTime.now());

    final key = box.keys
        .firstWhere((k) => box.get(k)?.id == _task.id, orElse: () => null);
    if (key != null) {
      await box.put(key, updatedTask);
      setState(() => _task = updatedTask);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Photo Uploaded (Simulated)!')));
      }
    }
  }

  void _completeTask() async {
    final userAsync = ref.read(authProvider);
    final currentUser = userAsync.value;
    if (currentUser == null) return;

    final box = Hive.box<TaskModel>('tasksBox');
    final updatedTask =
        _task.copyWith(status: 'done', updatedAt: DateTime.now());

    final key = box.keys
        .firstWhere((k) => box.get(k)?.id == _task.id, orElse: () => null);
    if (key != null) {
      await box.put(key, updatedTask);
      setState(() => _task = updatedTask);
    }

    // Award Points
    final userBox = Hive.box<UserModel>('usersBox');

    // Find current user in userBox to update points (persisted)
    final userKey = userBox.keys.firstWhere(
        (k) => userBox.get(k)?.id == currentUser.id,
        orElse: () => null);

    if (userKey != null) {
      final existingUser = userBox.get(userKey)!;
      final currentPoints = existingUser.currentPoints;
      const pointsReward = 20;
      final updatedWorker =
          existingUser.copyWith(currentPoints: currentPoints + pointsReward);
      await userBox.put(userKey, updatedWorker);
    }

    // Log Points
    final pointsBox = Hive.box<PointsModel>('pointsBox');
    await pointsBox.add(PointsModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      workerId: currentUser.id.toString(),
      points: 20,
      reason: 'Completed Task: ${_task.title}',
      timestamp: DateTime.now(),
      relatedTaskId: _task.id.toString(),
    ));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task Completed! +20 Points Earned!')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(_task.title,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.grey, size: 20),
                const SizedBox(width: 8),
                Text('Status: ${_task.status}',
                    style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Description
            const Text('Description',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_task.description,
                style: TextStyle(fontSize: 16, color: Colors.grey[800])),

            const SizedBox(height: 24),

            // Materials & Tools
            const Text('Requirements',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_task.materialsRequired.isNotEmpty) ...[
              const Text('Materials:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              ..._task.materialsRequired.map((m) => Text('• $m')),
              const SizedBox(height: 8),
            ],
            if (_task.toolsRequired.isNotEmpty) ...[
              const Text('Tools:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              ..._task.toolsRequired.map((t) => Text('• $t')),
            ],

            const SizedBox(height: 24),

            // Photos
            const Text('Progress Photos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_task.progressPhotos.isEmpty)
              const Text('No photos uploaded yet.'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _task.progressPhotos.map((path) {
                return Container(
                  height: 80,
                  width: 80,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, color: Colors.grey),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            // Actions
            if (_task.status == 'todo')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _startTask,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16)),
                  child: const Text('Start Task'),
                ),
              ),

            if (_task.status == 'in_progress') ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _requestTool,
                      icon: const Icon(Icons.build),
                      label: const Text('Request Tool'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _uploadProgress,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Upload Photo'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _completeTask,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16)),
                  child: const Text('Mark as Complete'),
                ),
              ),
            ],

            if (_task.status == 'done')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12)),
                child: const Column(
                  children: [
                    Icon(Icons.check_circle, size: 48, color: Colors.green),
                    SizedBox(height: 8),
                    Text('Task Completed',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

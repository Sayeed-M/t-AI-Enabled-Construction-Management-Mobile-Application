import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../domain/material_model.dart';
import '../../auth/domain/user_model.dart';
import 'widgets/materials_widgets.dart';

class MaterialRequestDetailScreen extends StatefulWidget {
  final MaterialRequestModel request;
  final bool isAdmin; // Passed from route args or determined by AuthProvider

  const MaterialRequestDetailScreen({
    super.key,
    required this.request,
    this.isAdmin = false,
  });

  @override
  State<MaterialRequestDetailScreen> createState() =>
      _MaterialRequestDetailScreenState();
}

class _MaterialRequestDetailScreenState
    extends State<MaterialRequestDetailScreen> {
  late MaterialRequestModel _request;

  @override
  void initState() {
    super.initState();
    _request = widget.request;
  }

  Future<void> _updateStatus(String status) async {
    final box = Hive.box<MaterialRequestModel>('materialsBox');
    final userBox = Hive.box<UserModel>('usersBox');

    // Get current admin user
    final adminUser = userBox.values.firstWhere(
      (u) => u.role.toLowerCase() == 'admin',
      orElse: () => userBox.values.first,
    );

    // Find key because Hive uses auto-increment keys or user-defined keys.
    // If add() was used, key is int.
    // We iterate to find matching ID. Ideally store key in model or use put(key, val).
    // For now, robust search:
    final key = box.keys
        .firstWhere((k) => box.get(k)?.id == _request.id, orElse: () => null);

    if (key != null) {
      final updated = _request.copyWith(
        status: status,
        decisionDate: DateTime.now(),
        decidedBy: adminUser.id,
      );

      await box.put(key, updated);
      setState(() => _request = updated);

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Request $status')));
      }
    }
  }

  Future<void> _deleteRequest() async {
    final box = Hive.box<MaterialRequestModel>('materialsBox');
    final key = box.keys
        .firstWhere((k) => box.get(k)?.id == _request.id, orElse: () => null);

    if (key != null) {
      await box.delete(key);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Request Deleted')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if user is Admin if isAdmin is not strictly passed
    // Ideally use Riverpod for Auth State

    return Scaffold(
      appBar: AppBar(title: const Text('Request Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusChip(status: _request.status),
                PriorityTag(priority: _request.priority),
              ],
            ),
            const SizedBox(height: 16),
            Text(_request.itemName,
                style: Theme.of(context).textTheme.headlineMedium),
            Text('${_request.quantity} ${_request.unit}',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: Colors.grey[700])),

            const SizedBox(height: 24),
            _buildDetailRow(Icons.calendar_today, 'Required Date',
                '${_request.requiredDate.day}/${_request.requiredDate.month}/${_request.requiredDate.year}'),
            const SizedBox(height: 12),
            _buildDetailRow(
                Icons.description,
                'Description',
                _request.description.isEmpty
                    ? 'No description'
                    : _request.description),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.person, 'Requested By',
                'Engineer ID: ${_request.requesterId}'),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.access_time, 'Created At',
                '${_request.createdAt.day}/${_request.createdAt.month}/${_request.createdAt.year}'),

            if (_request.status != 'Pending') ...[
              const Divider(height: 32),
              Text('Decision', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (_request.decisionDate != null)
                Text(
                    'By Admin on ${_request.decisionDate!.day}/${_request.decisionDate!.month}'),
            ],

            const SizedBox(height: 40),

            // Actions
            if (widget.isAdmin && _request.status == 'Pending')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _updateStatus('Rejected'),
                      style:
                          OutlinedButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _updateStatus('Approved'),
                      style:
                          FilledButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),

            if (!widget.isAdmin && _request.status == 'Pending')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _deleteRequest,
                  icon: const Icon(Icons.delete),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  label: const Text('Delete Request'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }
}

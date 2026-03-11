import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../domain/worker_leave_model.dart';

class LeaveRequestScreen extends ConsumerStatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  ConsumerState<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends ConsumerState<LeaveRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String _leaveType = 'Casual';
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _reasonController = TextEditingController();
  bool _isLoading = false;

  final List<String> _leaveTypes = ['Casual', 'Sick', 'Emergency', 'Planned'];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          // Reset end date if it's before new start date
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _submitRequest() async {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null || _endDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select both start and end dates')),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        final worker = ref.read(authProvider).value;
        if (worker == null) throw Exception('User not logged in');

        final leavesBox = Hive.box<WorkerLeaveModel>('workerLeavesBox');

        final newLeave = WorkerLeaveModel(
          id: const Uuid().v4(),
          workerId: int.parse(worker.id.toString()),
          workerName: worker.name,
          leaveType: _leaveType,
          fromDate: _startDate!,
          toDate: _endDate!,
          reason: _reasonController.text,
          appliedAt: DateTime.now(),
          status: 'pending',
        );

        await leavesBox.add(newLeave);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Leave Request Submitted Successfully')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Apply for Leave')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Leave Type',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _leaveType,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: _leaveTypes.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (val) => setState(() => _leaveType = val!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Start Date',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _selectDate(context, true),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                                border: OutlineInputBorder()),
                            child: Text(
                              _startDate == null
                                  ? 'Select Date'
                                  : DateFormat('dd MMM yyyy')
                                      .format(_startDate!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('End Date',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _selectDate(context, false),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                                border: OutlineInputBorder()),
                            child: Text(
                              _endDate == null
                                  ? 'Select Date'
                                  : DateFormat('dd MMM yyyy').format(_endDate!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Reason',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Why do you need leave?',
                ),
                maxLines: 3,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Please enter a reason' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Submit Request'),
                ),
              ),
              const SizedBox(height: 32),
              const Text('Request History',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const RequestHistoryList(),
            ],
          ),
        ),
      ),
    );
  }
}

class RequestHistoryList extends ConsumerWidget {
  const RequestHistoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worker = ref.watch(authProvider).value;
    if (worker == null) return const SizedBox.shrink();

    return ValueListenableBuilder(
      valueListenable:
          Hive.box<WorkerLeaveModel>('workerLeavesBox').listenable(),
      builder: (context, Box<WorkerLeaveModel> box, _) {
        final myLeaves = box.values
            .where((leave) => leave.workerId == worker.id)
            .toList()
          ..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));

        if (myLeaves.isEmpty) {
          return const Center(child: Text('No leave history found.'));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: myLeaves.length,
          itemBuilder: (context, index) {
            final leave = myLeaves[index];
            Color statusColor = Colors.orange;
            if (leave.status == 'approved') statusColor = Colors.green;
            if (leave.status == 'rejected') statusColor = Colors.red;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${leave.leaveType} Leave'),
                subtitle: Text(
                    '${DateFormat('dd MMM').format(leave.fromDate)} - ${DateFormat('dd MMM').format(leave.toDate)}'),
                trailing: Chip(
                  label: Text(leave.status.toUpperCase(),
                      style:
                          const TextStyle(color: Colors.white, fontSize: 10)),
                  backgroundColor: statusColor,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

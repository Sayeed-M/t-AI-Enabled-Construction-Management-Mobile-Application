import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../worker/domain/worker_request_model.dart';

class WorkerRequestApprovalScreen extends StatefulWidget {
  const WorkerRequestApprovalScreen({super.key});

  @override
  State<WorkerRequestApprovalScreen> createState() =>
      _WorkerRequestApprovalScreenState();
}

class _WorkerRequestApprovalScreenState
    extends State<WorkerRequestApprovalScreen> {
  static const String boxName = 'workerRequestsBox';

  @override
  void initState() {
    super.initState();
    _openBox();
  }

  Future<void> _openBox() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<WorkerRequestModel>(boxName);
    }
    // Seed dummy data
    final box = Hive.box<WorkerRequestModel>(boxName);
    if (box.isEmpty) {
      await box.put(
          '1',
          WorkerRequestModel(
              id: '1',
              workerId: '101',
              workerName: 'John Doe',
              type: 'Leave',
              description: 'Sick leave for 2 days',
              status: 'Pending',
              createdAt: DateTime.now()));
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!Hive.isBoxOpen(boxName)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Worker Requests')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<WorkerRequestModel>(boxName).listenable(),
        builder: (context, Box<WorkerRequestModel> box, _) {
          final requests =
              box.values.where((r) => r.status == 'Pending').toList();

          if (requests.isEmpty) {
            return const Center(child: Text('No pending requests'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(_getIcon(req.type)),
                  ),
                  title: Text('${req.type} - ${req.workerName}'),
                  subtitle: Text(req.description),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => _updateStatus(box, req, 'Approved'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _updateStatus(box, req, 'Rejected'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type.toLowerCase()) {
      case 'leave':
        return Icons.event_busy;
      case 'advance':
        return Icons.attach_money;
      default:
        return Icons.message;
    }
  }

  void _updateStatus(
      Box<WorkerRequestModel> box, WorkerRequestModel req, String status) {
    box.put(req.id, req.copyWith(status: status));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Request $status')));
  }
}

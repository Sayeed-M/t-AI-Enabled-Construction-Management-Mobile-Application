import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/material_model.dart';
import 'widgets/materials_widgets.dart';
import 'material_request_detail_screen.dart';

class MaterialsApprovalScreen extends StatefulWidget {
  const MaterialsApprovalScreen({super.key});

  @override
  State<MaterialsApprovalScreen> createState() =>
      _MaterialsApprovalScreenState();
}

class _MaterialsApprovalScreenState extends State<MaterialsApprovalScreen> {
  String _filterPriority = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pending Approvals')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text('Priority: '),
                DropdownButton<String>(
                  value: _filterPriority,
                  underline: const SizedBox(),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.blue),
                  items: ['All', 'Low', 'Medium', 'High', 'Critical']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _filterPriority = val!),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable:
                  Hive.box<MaterialRequestModel>('materialRequestsBox')
                      .listenable(),
              builder: (context, Box<MaterialRequestModel> box, _) {
                final pendingRequests = box.values
                    .where((r) => r.status == 'Pending')
                    .where((r) =>
                        _filterPriority == 'All' ||
                        r.priority == _filterPriority)
                    .toList();

                if (pendingRequests.isEmpty) {
                  return const Center(child: Text('No pending approvals'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: pendingRequests.length,
                  itemBuilder: (context, index) {
                    final request = pendingRequests[index];
                    return MaterialRequestCard(
                      request: request,
                      onTap: () {
                        // Navigate to detail with isAdmin = true
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => MaterialRequestDetailScreen(
                                    request: request, isAdmin: true)));
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../materials/domain/material_model.dart';
import 'widgets/materials_widgets.dart';

class MaterialApprovalScreen extends StatefulWidget {
  const MaterialApprovalScreen({super.key});

  @override
  State<MaterialApprovalScreen> createState() => _MaterialApprovalScreenState();
}

class _MaterialApprovalScreenState extends State<MaterialApprovalScreen> {
  // Access box directly via Hive or Repository. Repository is better abstraction,
  // but ValueListenableBuilder needs the box.
  // We can open the box in init.
  late Box<MaterialRequestModel> _box;
  bool _isInit = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    // Ensure box is open.
    // In a real app, this might be in a provider or injected.
    if (!Hive.isBoxOpen('materialRequestsBox')) {
      _box = await Hive.openBox<MaterialRequestModel>('materialRequestsBox');
    } else {
      _box = Hive.box<MaterialRequestModel>('materialRequestsBox');
    }

    // Seed if empty (Mock logic)
    if (_box.isEmpty) {
      await _box.put(
          1,
          MaterialRequestModel(
            id: 1,
            itemName: 'Cement Bags (50kg)',
            quantity: 100,
            unit: 'bags',
            status: 'Pending',
            projectId: 1,
            requesterId: 101,
            createdAt: DateTime.now(),
            requiredDate: DateTime.now().add(const Duration(days: 3)),
            priority: 'High',
            description: 'Urgent for foundation',
          ));
    }

    if (mounted) {
      setState(() {
        _isInit = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInit) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Material Approvals')),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (context, Box<MaterialRequestModel> box, _) {
          final requests = box.values.toList()
            ..sort(
                (a, b) => b.createdAt.compareTo(a.createdAt)); // Newest first

          if (requests.isEmpty) {
            return const Center(child: Text('No requests found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return MaterialRequestCard(
                request: req,
                onApprove: () => _updateStatus(req, 'Approved'),
                onReject: () => _updateStatus(req, 'Rejected'),
              );
            },
          );
        },
      ),
    );
  }

  void _updateStatus(MaterialRequestModel req, String status) {
    final updated = req.copyWith(
      status: status,
      decisionDate: DateTime.now(),
      decidedBy: 1, // Admin ID mock
    );
    _box.put(req.id, updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Request marked as $status')),
    );
  }
}

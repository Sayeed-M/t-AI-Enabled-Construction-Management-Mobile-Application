import 'package:hive_flutter/hive_flutter.dart';
import '../domain/material_model.dart'; // Ensure this points to MaterialRequestModel

class MaterialRepository {
  static const String _boxName =
      'materialRequestsBox'; // Changed box name to avoid conflicts if needed, or keep 'materialsBox' if that was the intent. Let's use specific name.

  Future<Box<MaterialRequestModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<MaterialRequestModel>(_boxName);
    } else {
      return await Hive.openBox<MaterialRequestModel>(_boxName);
    }
  }

  Future<void> addRequest(MaterialRequestModel request) async {
    final box = await _box;
    // Auto-increment ID if not set or collision?
    // The model has ID. Ideally, we let the repo assign ID or we rely on logic before.
    // For safety, let's re-assign ID based on box key if we want auto-increment.
    // But for now assuming the UI passed a valid ID or we generate it here.

    int id = request.id;
    if (box.containsKey(id)) {
      id = (box.keys.isEmpty
              ? 0
              : box.keys.map((e) => e as int).reduce((a, b) => a > b ? a : b)) +
          1;
    }

    final newRequest = request.copyWith(id: id);
    await box.put(id, newRequest);
  }

  Future<List<MaterialRequestModel>> getAllRequests() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<void> seedDummyData() async {
    final box = await _box;
    if (box.isEmpty) {
      await addRequest(MaterialRequestModel(
        id: 1,
        itemName: 'Cement Bags (50kg)',
        quantity: 100,
        unit: 'bags',
        status: 'Pending',
        projectId: 1,
        requesterId: 101, // Worker ID
        createdAt: DateTime.now(),
        requiredDate: DateTime.now().add(const Duration(days: 3)),
        priority: 'High',
        description: 'Urgent for foundation',
      ));
      await addRequest(MaterialRequestModel(
        id: 2,
        itemName: 'Steel Rods (12mm)',
        quantity: 500,
        unit: 'kg',
        status: 'Approved',
        projectId: 1,
        requesterId: 102, // Engineer ID
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        requiredDate: DateTime.now().add(const Duration(days: 5)),
        priority: 'Medium',
      ));
    }
  }

  Future<void> updateStatus(int id, String newStatus, {int? decidedBy}) async {
    final box = await _box;
    final request = box.get(id);
    if (request != null) {
      final updated = request.copyWith(
          status: newStatus,
          decisionDate: DateTime.now(),
          decidedBy: decidedBy);
      await box.put(id, updated);
    }
  }
}

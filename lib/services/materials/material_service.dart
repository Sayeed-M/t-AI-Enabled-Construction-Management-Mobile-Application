import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/materials/domain/material_inventory_model.dart';
import '../../features/materials/domain/material_request_model.dart';

final materialServiceProvider = Provider<MaterialService>((ref) {
  return MaterialService();
});

class MaterialService {
  static const String _inventoryBoxName = 'materialsInventoryBox';
  static const String _requestBoxName =
      'material_requests'; // Matches MaterialRepository

  Future<Box<MaterialInventoryModel>> get _inventoryBox async {
    if (Hive.isBoxOpen(_inventoryBoxName)) {
      return Hive.box<MaterialInventoryModel>(_inventoryBoxName);
    } else {
      return await Hive.openBox<MaterialInventoryModel>(_inventoryBoxName);
    }
  }

  Future<Box<MaterialRequestModel>> get _requestBox async {
    if (Hive.isBoxOpen(_requestBoxName)) {
      return Hive.box<MaterialRequestModel>(_requestBoxName);
    } else {
      return await Hive.openBox<MaterialRequestModel>(_requestBoxName);
    }
  }

  Future<List<MaterialInventoryModel>> getInventory() async {
    final box = await _inventoryBox;
    return box.values.toList();
  }

  Future<void> addStock(String materialId, double quantity) async {
    final box = await _inventoryBox;
    final material = box.get(materialId);
    if (material != null) {
      final newStock = material.currentStock + quantity;
      await box.put(
          materialId,
          material.copyWith(
              currentStock: newStock, lastUpdated: DateTime.now()));
    }
  }

  Future<void> createRequest(MaterialRequestModel request) async {
    final box = await _requestBox;
    await box.add(request); // Or use put(id, req)
  }

  Future<List<MaterialRequestModel>> getPendingRequests() async {
    final box = await _requestBox;
    return box.values.where((r) => r.status == 'pending').toList();
  }

  Future<void> approveRequest(String requestId) async {
    // Assuming requestId is matching index or key if we store map?
    // Repository used add() so keys are auto-incrementing int unless defined.
    // If Model has ID, we should use ID as key.
    // Assuming here keys are retrievable. Ideally we stick to ID as key.
    // For MVP, we scan values for ID.
    final box = await _requestBox;
    final Map<dynamic, MaterialRequestModel> map = box.toMap();
    dynamic keyHelper;
    map.forEach((key, value) {
      if (value.id == requestId) {
        keyHelper = key;
      }
    });

    if (keyHelper != null) {
      final request = box.get(keyHelper)!;
      // Deduct stock if we had links to inventory items?
      // MaterialRequestModel has itemName. Need to fuzzy match or link explicitly.
      // For now just update status.
      await box.put(keyHelper, request.copyWith(status: 'approved'));
    }
  }
}

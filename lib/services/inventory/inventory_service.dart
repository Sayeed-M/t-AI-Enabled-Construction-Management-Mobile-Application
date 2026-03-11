import 'package:hive_flutter/hive_flutter.dart';
import '../../features/tools/domain/tool_model.dart';
import '../../features/tools/domain/tool_request_model.dart';
import '../../features/materials/domain/material_inventory_model.dart';

class InventoryService {
  static final InventoryService _instance = InventoryService._internal();
  static InventoryService get instance => _instance;
  InventoryService._internal();

  // --- TOOLS MANAGEMENT ---

  Future<void> addTool(ToolModel tool) async {
    final box = Hive.box<ToolModel>('toolsInventoryBox');
    await box.put(tool.id, tool);
  }

  Future<void> updateToolQuantity(String toolId, int newTotal) async {
    final box = Hive.box<ToolModel>('toolsInventoryBox');
    final tool = box.get(toolId);
    if (tool != null) {
      final diff = newTotal - tool.totalQuantity;
      final newAvailable = tool.availableQuantity + diff;

      final updatedTool = tool.copyWith(
        totalQuantity: newTotal,
        availableQuantity: newAvailable < 0 ? 0 : newAvailable,
      );
      await box.put(toolId, updatedTool);
    }
  }

  // Returns true if processed, false if insufficient stock
  Future<bool> issueTool(String toolId) async {
    final box = Hive.box<ToolModel>('toolsInventoryBox');
    final tool = box.get(toolId);

    if (tool != null && tool.availableQuantity > 0) {
      final updatedTool = tool.copyWith(
        availableQuantity: tool.availableQuantity - 1,
      );
      await box.put(toolId, updatedTool);
      return true;
    }
    return false;
  }

  static const String toolRequestsBox = 'toolRequestsBox';

  Future<void> returnTool(String toolId, String condition) async {
    final box = Hive.box<ToolModel>('toolsInventoryBox');
    final tool = box.get(toolId);

    if (tool != null) {
      final updatedTool = tool.copyWith(
        availableQuantity:
            (tool.availableQuantity + 1).clamp(0, tool.totalQuantity),
        condition: condition,
      );
      await box.put(toolId, updatedTool);
    }
  }

  // --- TOOL REQUESTS ---

  Future<void> requestTool(
      String toolId, String workerId, String workerName, String reason) async {
    final box =
        await Hive.openBox<ToolRequestModel>(toolRequestsBox); // Ensure open
    final request = ToolRequestModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      toolName: 'Unknown Tool', // Ideally fetch tool name
      workerId: workerId,
      workerName: workerName,
      reason: reason,
      status: 'Pending',
      requestedAt: DateTime.now(),
      toolId: toolId,
    );
    // Ideally fetch tool name logic here
    final toolBox = Hive.box<ToolModel>('toolsInventoryBox');
    final tool = toolBox.get(toolId);
    if (tool != null) {
      await box.put(request.id, request.copyWith(toolName: tool.name));
    } else {
      await box.put(request.id, request);
    }
  }

  Future<void> updateToolRequestStatus(String requestId, String status) async {
    final box = await Hive.openBox<ToolRequestModel>(toolRequestsBox);
    final request = box.get(requestId);
    if (request != null) {
      await box.put(requestId, request.copyWith(status: status));
    }
  }

  Future<void> approveToolRequest(
      String requestId, String toolId, String workerId) async {
    final success = await issueTool(toolId);
    if (success) {
      await updateToolRequestStatus(requestId, 'Approved');
      // Link tool to worker? logic could vary.
    } else {
      throw Exception('Insufficient Stock');
    }
  }

  // --- MATERIALS MANAGEMENT ---

  Future<void> addMaterial(MaterialInventoryModel material) async {
    final box = Hive.box<MaterialInventoryModel>('materialsInventoryBox');
    await box.put(material.id, material);
  }

  Future<void> updateMaterialStock(
      String materialId, double quantityToAdd) async {
    final box = Hive.box<MaterialInventoryModel>('materialsInventoryBox');
    final material = box.get(materialId);

    if (material != null) {
      final newStock = material.currentStock + quantityToAdd;
      final updatedMaterial = material.copyWith(
        currentStock: newStock < 0 ? 0 : newStock,
        lastUpdated: DateTime.now(),
      );
      await box.put(materialId, updatedMaterial);
    }
  }
}

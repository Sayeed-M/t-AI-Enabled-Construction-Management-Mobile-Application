import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/tools/domain/tool_model.dart';
import '../../features/tools/domain/tool_request_model.dart';

// Replacing/Enhancing InventoryService logic for Tools
final toolServiceProvider = Provider<ToolService>((ref) {
  return ToolService();
});

class ToolService {
  static const String _inventoryBoxName = 'toolsInventoryBox';
  static const String _requestBoxName = 'toolRequestsBox';

  Future<Box<ToolModel>> get _inventoryBox async {
    if (Hive.isBoxOpen(_inventoryBoxName)) {
      return Hive.box<ToolModel>(_inventoryBoxName);
    } else {
      return await Hive.openBox<ToolModel>(_inventoryBoxName);
    }
  }

  Future<Box<ToolRequestModel>> get _requestBox async {
    if (Hive.isBoxOpen(_requestBoxName)) {
      return Hive.box<ToolRequestModel>(_requestBoxName);
    } else {
      return await Hive.openBox<ToolRequestModel>(_requestBoxName);
    }
  }

  Future<List<ToolModel>> getAllTools() async {
    final box = await _inventoryBox;
    return box.values.toList();
  }

  Future<List<ToolRequestModel>> getPendingRequests() async {
    final box = await _requestBox;
    return box.values.where((r) => r.status == 'Pending').toList();
  }

  Future<List<ToolRequestModel>> getRequestsForWorker(String workerId) async {
    final box = await _requestBox;
    return box.values.where((r) => r.workerId == workerId).toList();
  }

  Future<void> addTool(ToolModel tool) async {
    final box = await _inventoryBox;
    await box.put(tool.id, tool);
  }

  Future<void> requestTool(ToolRequestModel request) async {
    final box = await _requestBox;
    await box.put(request.id, request);
  }

  Future<void> approveRequest(String requestId) async {
    final reqBox = await _requestBox;
    final request = reqBox.get(requestId);
    if (request == null) return;
    if (request.toolId == null) return; // Cannot approve without linked tool

    final invBox = await _inventoryBox;
    final tool = invBox.get(request.toolId);

    if (tool != null && tool.availableQuantity > 0) {
      // Deduct stock
      final updatedTool =
          tool.copyWith(availableQuantity: tool.availableQuantity - 1);
      await invBox.put(tool.id, updatedTool);

      // Update Request
      final updatedReq = request.copyWith(status: 'Approved');
      await reqBox.put(request.id, updatedReq);
    } else {
      throw Exception('Insufficient Stock');
    }
  }

  Future<void> returnTool(String requestId, String condition) async {
    final reqBox = await _requestBox;
    final request = reqBox.get(requestId);
    if (request == null) return;
    if (request.toolId == null) return;

    final invBox = await _inventoryBox;
    final tool = invBox.get(request.toolId);

    if (tool != null) {
      final updatedTool =
          tool.copyWith(availableQuantity: tool.availableQuantity + 1);
      await invBox.put(tool.id, updatedTool);

      final updatedReq =
          request.copyWith(status: 'Returned', returnDate: DateTime.now());
      await reqBox.put(request.id, updatedReq);
    }
  }
}

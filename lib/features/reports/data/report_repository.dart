import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../domain/report_model.dart';

class ReportRepository {
  static const String _boxName = 'reportsBox';

  Future<Box<ReportModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<ReportModel>(_boxName);
    } else {
      return await Hive.openBox<ReportModel>(_boxName);
    }
  }

  Future<void> addReport(ReportModel report) async {
    final box = await _box;
    await box.put(report.id, report);
  }

  Future<List<ReportModel>> getAllReports() async {
    // Fallback if adapter not ready
    if (!Hive.isAdapterRegistered(3)) {
      return [];
    }
    final box = await _box;
    return box.values.toList();
  }

  /// Compresses and saves an image to the app's document directory.
  /// Returns the local file path of the saved image.
  Future<String?> saveImage(File file) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}';
      final targetPath = p.join(directory.path, 'report_images', fileName);

      // Ensure directory exists
      final imageDir = Directory(p.join(directory.path, 'report_images'));
      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }

      // Compress and save
      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70, // Reasonable quality for construction reports
      );

      return result?.path;
    } catch (e) {
      debugPrint('Image Save Error: $e');
      return null;
    }
  }
}

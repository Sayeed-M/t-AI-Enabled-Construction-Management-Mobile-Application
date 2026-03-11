import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';

class PdfGenerator {
  /// Generates a Daily Report PDF
  /// Returns the file path to the generated PDF
  static Future<String> generateDailyReport({
    required String projectName,
    required DateTime date,
    required String description,
    required List<String> imagePaths,
    required String location,
    required int workersPresent,
    required List<Map<String, String>> materialUsage,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Text(
                'DAILY SITE REPORT',
                style:
                    pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 20),

              // Project Info
              pw.Text('Project: $projectName',
                  style: const pw.TextStyle(fontSize: 16)),
              pw.Text('Date: ${date.day}/${date.month}/${date.year}',
                  style: const pw.TextStyle(fontSize: 14)),
              pw.Text('Location: $location', style: const pw.TextStyle(fontSize: 12)),
              pw.Divider(),
              pw.SizedBox(height: 20),

              // Attendance
              pw.Text('Attendance',
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Text('Workers Present: $workersPresent'),
              pw.SizedBox(height: 20),

              // Progress Notes
              pw.Text('Progress Notes',
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Text(description),
              pw.SizedBox(height: 20),

              // Material Usage
              if (materialUsage.isNotEmpty) ...[
                pw.Text('Material Usage',
                    style: pw.TextStyle(
                        fontSize: 16, fontWeight: pw.FontWeight.bold)),
                ...materialUsage.map((m) =>
                    pw.Text('• ${m['name']}: ${m['quantity']} ${m['unit']}')),
                pw.SizedBox(height: 20),
              ],

              // Photos Note
              if (imagePaths.isNotEmpty)
                pw.Text('${imagePaths.length} photos attached'),

              // Footer
              pw.Spacer(),
              pw.Divider(),
              pw.Text(
                  'Generated on ${DateTime.now().toString().split('.').first}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
            ],
          );
        },
      ),
    );

    // Save to file
    final outputDir = Directory.systemTemp;
    final file = File(
        '${outputDir.path}/daily_report_${date.millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());

    return file.path;
  }
}

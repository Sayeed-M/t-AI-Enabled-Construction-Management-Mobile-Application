import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/projects/domain/project_model.dart';

class PdfService {
  Future<Uint8List> generateProjectReport(ProjectModel project) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Project Report: ${project.name}',
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Location: ${project.location}'),
              pw.Text('Status: ${project.status}'),
              pw.Text(
                  'Start Date: ${project.startDate?.toIso8601String().split('T')[0] ?? "N/A"}'),
              pw.Text(
                  'End Date: ${project.endDate?.toIso8601String().split('T')[0] ?? "N/A"}'),
              pw.SizedBox(height: 20),
              pw.Header(level: 1, child: pw.Text('Progress')),
              pw.Text(
                  'Current Progress: ${(project.progress * 100).toStringAsFixed(1)}%'),
              // Add more sections: Financials, Issues, etc. if data available
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  Future<void> printReport(ProjectModel project) async {
    final pdfBytes = await generateProjectReport(project);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
    );
  }
}

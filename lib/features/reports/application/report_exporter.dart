import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/report_export.dart';
import '../domain/reports.dart';

enum ExportFormat { csv, pdf }

class ExportResult {
  const ExportResult({
    required this.format,
    required this.fileName,
    required this.bytes,
    this.savedPath,
  });

  final ExportFormat format;
  final String fileName;
  final Uint8List bytes;
  final String? savedPath;
}

abstract interface class ReportExporter {
  Future<ExportResult> exportReport(StoreReport report, ExportFormat format);
}

class OfflineReportExporter implements ReportExporter {
  const OfflineReportExporter();

  @override
  Future<ExportResult> exportReport(
    StoreReport report,
    ExportFormat format,
  ) async {
    final ext = format == ExportFormat.csv ? 'csv' : 'pdf';
    final fileName =
        'sari-report-${report.range.effectiveStart}-to-${report.range.effectiveEnd}.$ext';
    final bytes = format == ExportFormat.csv
        ? Uint8List.fromList(utf8.encode(generateReportCsv(report)))
        : generateReportPdfBytes(report);

    String? savedPath;
    if (!kIsWeb) {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      savedPath = file.path;
    }
    return ExportResult(
      format: format,
      fileName: fileName,
      bytes: bytes,
      savedPath: savedPath,
    );
  }
}

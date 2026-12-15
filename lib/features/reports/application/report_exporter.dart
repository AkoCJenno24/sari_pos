import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/report_export.dart';
import '../domain/reports.dart';

enum ExportFormat { csv, pdf }

class ExportResult {
  const ExportResult({
    required this.format,
    required this.fileName,
    required this.bytes,
    this.savedPath,
    this.shared = false,
  });

  final ExportFormat format;
  final String fileName;
  final Uint8List bytes;
  final String? savedPath;
  final bool shared;
}

abstract interface class ReportExporter {
  Future<ExportResult> exportReport(StoreReport report, ExportFormat format);
}

typedef NativeShareInvoker = Future<bool> Function(
  XFile file,
  String subject,
  String text,
);

class OfflineReportExporter implements ReportExporter {
  const OfflineReportExporter({this.openShareSheet = true, this.shareInvoker});

  final bool openShareSheet;
  final NativeShareInvoker? shareInvoker;

  @override
  Future<ExportResult> exportReport(
    StoreReport report,
    ExportFormat format,
  ) async {
    final ext = format == ExportFormat.csv ? 'csv' : 'pdf';
    final mimeType = format == ExportFormat.csv
        ? 'text/csv'
        : 'application/pdf';
    final fileName =
        'sari-report-${report.range.effectiveStart}-to-${report.range.effectiveEnd}.$ext';
    final bytes = format == ExportFormat.csv
        ? Uint8List.fromList(utf8.encode(generateReportCsv(report)))
        : generateReportPdfBytes(report);

    String? savedPath;
    if (!kIsWeb) {
      try {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes, flush: true);
        savedPath = file.path;
      } on MissingPluginException {
        savedPath = null;
      }
    }

    var shared = false;
    if (openShareSheet) {
      final xfile = savedPath != null
          ? XFile(savedPath, mimeType: mimeType, name: fileName)
          : XFile.fromData(bytes, mimeType: mimeType, name: fileName);
      final subject =
          'Sari POS Report (${report.range.effectiveStart} to ${report.range.effectiveEnd})';
      final text = 'Sari POS ${ext.toUpperCase()} report';
      try {
        if (shareInvoker != null) {
          shared = await shareInvoker!(xfile, subject, text);
        } else {
          final outcome = await SharePlus.instance.share(
            ShareParams(files: [xfile], subject: subject, text: text),
          );
          shared = outcome.status != ShareResultStatus.unavailable;
        }
      } on MissingPluginException {
        shared = false;
      }
    }

    return ExportResult(
      format: format,
      fileName: fileName,
      bytes: bytes,
      savedPath: savedPath,
      shared: shared,
    );
  }
}

import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';

enum ScanStatus { scanned, cancelled, permissionDenied, unavailable }

typedef ScanResult = ({ScanStatus status, String? code});

typedef ContinuousScanFeedback = ({bool found, String message});

abstract interface class BarcodeScanner {
  Future<ScanResult> scan(BuildContext context);
}

/// Optional capability for camera scanners that stay open across multiple scans
/// during checkout until the cashier taps Done or navigates back.
abstract interface class ContinuousBarcodeScanner implements BarcodeScanner {
  Future<ScanStatus> scanContinuous(
    BuildContext context, {
    required ContinuousScanFeedback Function(String code) onCode,
    Listenable? summaryListenable,
    String Function()? summaryBuilder,
  });
}

/// Offline barcode entry dialog that works without camera plugins and supports
/// keyboard-wedge/USB/Bluetooth scanners or manual barcode entry.
class OfflineBarcodeScanner implements BarcodeScanner {
  const OfflineBarcodeScanner();

  @override
  Future<ScanResult> scan(BuildContext context) async {
    final code = await showEntrySheet<String>(
      context,
      child: const _OfflineBarcodeDialog(),
    );
    if (code == null || code.isEmpty) {
      return (status: ScanStatus.cancelled, code: null);
    }
    return (status: ScanStatus.scanned, code: code);
  }
}

class _OfflineBarcodeDialog extends StatefulWidget {
  const _OfflineBarcodeDialog();

  @override
  State<_OfflineBarcodeDialog> createState() => _OfflineBarcodeDialogState();
}

class _OfflineBarcodeDialogState extends State<_OfflineBarcodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return EntryForm(
      fields: [
        Text(
          t('Scan barcode', 'I-scan ang barcode'),
          style: context.strongStyle.copyWith(fontSize: 20),
        ),
        gap,
        Text(
          t(
            'Scan with a barcode reader or type the barcode offline.',
            'I-scan gamit ang barcode reader o i-type ang barcode kahit offline.',
          ),
        ),
        gap,
        TextField(
          key: const ValueKey('offline-barcode-input'),
          controller: _controller,
          autocorrect: false,
          enableSuggestions: false,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.qr_code),
            labelText: t('Barcode', 'Barcode'),
          ),
        ),
      ],
      submitKey: const ValueKey('offline-barcode-submit'),
      label: t('Find item', 'Hanapin'),
      onSubmit: _submit,
    );
  }
}

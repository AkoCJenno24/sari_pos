import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';

enum ScanStatus { scanned, cancelled, permissionDenied, unavailable }

typedef ScanResult = ({ScanStatus status, String? code});

abstract interface class BarcodeScanner {
  Future<ScanResult> scan(BuildContext context);
}

/// Offline barcode entry dialog that works without camera plugins and supports
/// keyboard-wedge/USB/Bluetooth scanners or manual barcode entry.
class OfflineBarcodeScanner implements BarcodeScanner {
  const OfflineBarcodeScanner();

  @override
  Future<ScanResult> scan(BuildContext context) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _OfflineBarcodeDialog(),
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
    return AlertDialog(
      title: Text(t('Scan barcode', 'I-scan ang barcode')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: t('Barcode', 'Barcode'),
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t('Cancel', 'Kanselahin')),
        ),
        FilledButton(
          key: const ValueKey('offline-barcode-submit'),
          onPressed: _submit,
          child: Text(t('Find item', 'Hanapin')),
        ),
      ],
    );
  }
}

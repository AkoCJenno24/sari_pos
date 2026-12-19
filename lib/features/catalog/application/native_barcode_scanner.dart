import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import 'barcode_scanner.dart';

/// Camera-based barcode scanner backed by `mobile_scanner` with graceful
/// permission-denied handling and a manual-entry fallback button.
class NativeBarcodeScanner implements BarcodeScanner {
  const NativeBarcodeScanner();

  @override
  Future<ScanResult> scan(BuildContext context) async {
    final result = await Navigator.push<ScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const _CameraBarcodePage()),
    );
    return result ?? (status: ScanStatus.cancelled, code: null);
  }
}

class _CameraBarcodePage extends StatefulWidget {
  const _CameraBarcodePage();

  @override
  State<_CameraBarcodePage> createState() => _CameraBarcodePageState();
}

class _CameraBarcodePageState extends State<_CameraBarcodePage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish(ScanResult result) {
    if (_handled || !mounted) return;
    _handled = true;
    Navigator.pop(context, result);
  }

  Future<void> _fallbackManual() async {
    final res = await const OfflineBarcodeScanner().scan(context);
    if (res.status == ScanStatus.scanned) {
      _finish(res);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: context.colors.heroBg,
        foregroundColor: Colors.white,
        title: Text(t('Scan barcode', 'I-scan ang barcode')),
        actions: [
          IconButton(
            tooltip: t('Flashlight', 'Ilaw'),
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: () async {
              try {
                await _controller.toggleTorch();
                if (mounted) setState(() => _torchOn = !_torchOn);
              } catch (_) {
                // Device may lack a camera flash or torch control.
              }
            },
          ),
          TextButton(
            onPressed: _fallbackManual,
            child: Text(
              t('Type', 'I-type'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) {
          for (final barcode in capture.barcodes) {
            final value = barcode.rawValue?.trim();
            if (value != null && value.isNotEmpty) {
              _finish((status: ScanStatus.scanned, code: value));
              return;
            }
          }
        },
        errorBuilder: (context, error) {
          final denied =
              error.errorCode == MobileScannerErrorCode.permissionDenied;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.no_photography,
                    size: 56,
                    color: Colors.white70,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    denied
                        ? t(
                            'Camera permission denied. You can still search by name or type the barcode.',
                            'Walang pahintulot sa camera. Maaari pa ring maghanap o mag-type ng barcode.',
                          )
                        : t(
                            'Camera scanner unavailable on this device.',
                            'Hindi magamit ang camera scanner sa teleponong ito.',
                          ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _fallbackManual,
                    child: Text(t('Type Barcode', 'I-type ang Barcode')),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _finish((
                      status: denied
                          ? ScanStatus.permissionDenied
                          : ScanStatus.unavailable,
                      code: null,
                    )),
                    child: Text(
                      t('Back to Search', 'Bumalik sa Paghahanap'),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

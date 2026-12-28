import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  bool _typing = false;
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
    if (_typing || _handled) return;
    _typing = true;
    final ScanResult res;
    try {
      res = await const OfflineBarcodeScanner().scan(context);
    } finally {
      _typing = false;
    }
    if (!mounted) return;
    if (res.status == ScanStatus.scanned) {
      _finish(res);
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      if (mounted) setState(() => _torchOn = !_torchOn);
    } catch (_) {
      // Device may lack a camera flash or torch control.
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final guideColor = c.primaryStrong;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: c.heroBg,
        foregroundColor: c.onHero,
        title: Text(t('Scan barcode', 'I-scan ang barcode')),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            overlayBuilder: (context, box) => IgnorePointer(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: box.maxWidth * .82,
                      height: box.maxHeight * .24,
                      decoration: BoxDecoration(
                        border: Border.all(color: guideColor, width: 3),
                        borderRadius: corners,
                      ),
                      alignment: Alignment.center,
                      child: Divider(
                        color: guideColor,
                        thickness: 1.5,
                        indent: 10,
                        endIndent: 10,
                      ),
                    ),
                    if (box.maxHeight > 200) ...[
                      gap,
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.black87,
                          borderRadius: controlCorners,
                        ),
                        child: Text(
                          t(
                            'Center the barcode in the frame',
                            'Itapat ang barcode sa gitna ng kahon',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            onDetect: (capture) {
              if (_typing || _handled || !mounted) return;
              for (final barcode in capture.barcodes) {
                final value = barcode.rawValue?.trim();
                if (value != null && value.isNotEmpty) {
                  HapticFeedback.mediumImpact();
                  _finish((status: ScanStatus.scanned, code: value));
                  return;
                }
              }
            },
            errorBuilder: (context, error) {
              final denied =
                  error.errorCode == MobileScannerErrorCode.permissionDenied;
              return Center(
                child: SingleChildScrollView(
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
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
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(48, 48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: controlCorners,
                        ),
                      ),
                      onPressed: _toggleTorch,
                      icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
                      label: Text(t('Flashlight', 'Ilaw')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.heroBg,
                        foregroundColor: c.onHero,
                        minimumSize: const Size(48, 48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: controlCorners,
                        ),
                      ),
                      onPressed: _fallbackManual,
                      icon: const Icon(Icons.keyboard_alt_outlined),
                      label: Text(t('Type Barcode', 'I-type')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

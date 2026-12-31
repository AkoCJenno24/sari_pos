import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import 'barcode_scanner.dart';

/// Camera-based barcode scanner backed by `mobile_scanner` with graceful
/// permission-denied handling, continuous checkout mode, and a manual-entry
/// fallback button.
class NativeBarcodeScanner implements ContinuousBarcodeScanner {
  const NativeBarcodeScanner();

  @override
  Future<ScanResult> scan(BuildContext context) async {
    final result = await Navigator.push<ScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const _CameraBarcodePage()),
    );
    return result ?? (status: ScanStatus.cancelled, code: null);
  }

  @override
  Future<ScanStatus> scanContinuous(
    BuildContext context, {
    required ContinuousScanFeedback Function(String code) onCode,
    Listenable? summaryListenable,
    String Function()? summaryBuilder,
  }) async {
    final result = await Navigator.push<ScanResult>(
      context,
      MaterialPageRoute(
        builder: (_) => _CameraBarcodePage(
          onCode: onCode,
          summaryListenable: summaryListenable,
          summaryBuilder: summaryBuilder,
        ),
      ),
    );
    return result?.status ?? ScanStatus.cancelled;
  }
}

class _CameraBarcodePage extends StatefulWidget {
  const _CameraBarcodePage({
    this.onCode,
    this.summaryListenable,
    this.summaryBuilder,
  });

  final ContinuousScanFeedback Function(String code)? onCode;
  final Listenable? summaryListenable;
  final String Function()? summaryBuilder;

  bool get isContinuous => onCode != null;

  @override
  State<_CameraBarcodePage> createState() => _CameraBarcodePageState();
}

class _CameraBarcodePageState extends State<_CameraBarcodePage> {
  static const _soundChannel = MethodChannel('ph.saripos.app/scan_sound');
  static const Duration _sameCodeCooldown = Duration(milliseconds: 1400);
  static const Duration _differentCodeCooldown = Duration(milliseconds: 500);

  late final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: widget.isContinuous
        ? DetectionSpeed.normal
        : DetectionSpeed.noDuplicates,
  );
  bool _handled = false;
  bool _typing = false;
  bool _torchOn = false;
  bool _soundOn = true;
  String? _lastCode;
  DateTime? _lastScanAt;
  ContinuousScanFeedback? _feedback;

  Future<void> _playScanSound({required bool success}) async {
    if (!_soundOn) return;
    try {
      await _soundChannel.invokeMethod<void>(success ? 'beep' : 'error');
    } catch (_) {
      // Fallback when native channel is unavailable (e.g., iOS/desktop/tests).
      await SystemSound.play(SystemSoundType.click);
    }
  }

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

  void _handleContinuousCode(String code, {bool bypassCooldown = false}) {
    final onCode = widget.onCode;
    if (onCode == null || !mounted) return;
    final now = DateTime.now();
    if (!bypassCooldown && _lastScanAt != null) {
      final elapsed = now.difference(_lastScanAt!);
      final limit = code == _lastCode
          ? _sameCodeCooldown
          : _differentCodeCooldown;
      if (elapsed < limit) return;
    }
    _lastCode = code;
    _lastScanAt = now;
    HapticFeedback.mediumImpact();
    final fb = onCode(code);
    _playScanSound(success: fb.found);
    if (mounted) {
      setState(() => _feedback = fb);
    }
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
    if (res.status == ScanStatus.scanned && res.code != null) {
      if (widget.isContinuous) {
        _handleContinuousCode(res.code!, bypassCooldown: true);
      } else {
        _finish(res);
      }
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
        title: Text(
          widget.isContinuous
              ? t('Scan items', 'Mag-scan ng paninda')
              : t('Scan barcode', 'I-scan ang barcode'),
        ),
        actions: [
          IconButton(
            key: const ValueKey('scanner-sound-toggle'),
            tooltip: _soundOn
                ? t('Mute scan beep', 'I-mute ang tunog')
                : t('Unmute scan beep', 'I-on ang tunog'),
            onPressed: () => setState(() => _soundOn = !_soundOn),
            icon: Icon(
              _soundOn ? Icons.volume_up_outlined : Icons.volume_off_outlined,
            ),
          ),
        ],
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
                  if (widget.isContinuous) {
                    _handleContinuousCode(value);
                  } else {
                    HapticFeedback.mediumImpact();
                    _playScanSound(success: true);
                    _finish((status: ScanStatus.scanned, code: value));
                  }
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
          if (widget.isContinuous && _feedback != null)
            Positioned(
              left: 16,
              right: 16,
              top: 12,
              child: Container(
                key: const ValueKey('continuous-scan-feedback'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _feedback!.found ? c.heroBg : c.danger,
                  borderRadius: controlCorners,
                ),
                child: Row(
                  children: [
                    Icon(
                      _feedback!.found
                          ? Icons.check_circle_outline_rounded
                          : Icons.error_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _feedback!.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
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
                          icon: Icon(
                            _torchOn ? Icons.flash_on : Icons.flash_off,
                          ),
                          label: Text(t('Flashlight', 'Ilaw')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: widget.isContinuous
                                ? Colors.black87
                                : c.heroBg,
                            foregroundColor: Colors.white,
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
                  if (widget.isContinuous) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: corners,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child:
                                widget.summaryListenable != null &&
                                    widget.summaryBuilder != null
                                ? ListenableBuilder(
                                    listenable: widget.summaryListenable!,
                                    builder: (_, _) => Text(
                                      widget.summaryBuilder!(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.strongStyle.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                  )
                                : Text(
                                    t('Ready to scan', 'Handang mag-scan'),
                                    style: context.strongStyle.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            key: const ValueKey('continuous-scan-done'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(84, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                            ),
                            onPressed: () => _finish((
                              status: ScanStatus.scanned,
                              code: null,
                            )),
                            child: Text(t('Done', 'Tapos na')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../domain/photo_crop.dart';

/// Full-screen interactive move-and-crop editor for product photos.
///
/// Lets the cashier drag (move) and pinch/button-zoom the picked image inside
/// a 1:1 square frame (with a circular avatar preview guide) and returns the
/// cropped `512x512` PNG bytes, or `null` if cancelled.
class ProductPhotoCropPage extends StatefulWidget {
  const ProductPhotoCropPage({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<ProductPhotoCropPage> createState() => _ProductPhotoCropPageState();
}

class _ProductPhotoCropPageState extends State<ProductPhotoCropPage> {
  final TransformationController _controller = TransformationController();

  ui.Image? _decodedImage;
  String? _decodeError;
  double? _viewportSize;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _decodeSourceImage();
  }

  @override
  void dispose() {
    _controller.dispose();
    _decodedImage?.dispose();
    super.dispose();
  }

  Future<void> _decodeSourceImage() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.imageBytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _decodedImage = frame.image;
        _decodeError = null;
      });
      if (_viewportSize != null) {
        _resetTransform(_viewportSize!);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _decodeError = 'decode_failed';
      });
    }
  }

  void _ensureTransformForViewport(double viewportSize) {
    final img = _decodedImage;
    if (img == null) return;
    if (_viewportSize == null) {
      _viewportSize = viewportSize;
      _controller.value = computeInitialCoverMatrix(
        imageWidth: img.width.toDouble(),
        imageHeight: img.height.toDouble(),
        viewportSize: viewportSize,
      );
    } else if ((_viewportSize! - viewportSize).abs() > 0.5) {
      _viewportSize = viewportSize;
      _controller.value = clampCropTransform(
        transform: _controller.value,
        imageWidth: img.width.toDouble(),
        imageHeight: img.height.toDouble(),
        viewportSize: viewportSize,
      );
    }
  }

  void _resetTransform(double viewportSize) {
    final img = _decodedImage;
    if (img == null) return;
    setState(() {
      _viewportSize = viewportSize;
      _controller.value = computeInitialCoverMatrix(
        imageWidth: img.width.toDouble(),
        imageHeight: img.height.toDouble(),
        viewportSize: viewportSize,
      );
    });
  }

  void _clampCurrentTransform() {
    final img = _decodedImage;
    final size = _viewportSize;
    if (img == null || size == null) return;
    final clamped = clampCropTransform(
      transform: _controller.value,
      imageWidth: img.width.toDouble(),
      imageHeight: img.height.toDouble(),
      viewportSize: size,
    );
    if (clamped != _controller.value) {
      _controller.value = clamped;
    }
    if (mounted) setState(() {});
  }

  void _stepZoom(double factor) {
    final img = _decodedImage;
    final size = _viewportSize;
    if (img == null || size == null || _exporting) return;
    setState(() {
      _controller.value = zoomTransformAroundCenter(
        current: _controller.value,
        scaleFactor: factor,
        imageWidth: img.width.toDouble(),
        imageHeight: img.height.toDouble(),
        viewportSize: size,
      );
    });
  }

  Future<void> _confirmCrop() async {
    final img = _decodedImage;
    final size = _viewportSize;
    if (img == null || size == null || _exporting) return;

    setState(() => _exporting = true);
    try {
      final sourceRect = computeSourceCropRect(
        transform: _controller.value,
        imageWidth: img.width.toDouble(),
        imageHeight: img.height.toDouble(),
        viewportSize: size,
      );
      final outputSize = kCroppedProductPhotoSize;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        img,
        sourceRect,
        Rect.fromLTWH(0, 0, outputSize.toDouble(), outputSize.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final croppedImage = await picture.toImage(outputSize, outputSize);
      picture.dispose();
      final byteData = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      croppedImage.dispose();

      if (!mounted) return;
      if (byteData == null) {
        setState(() => _exporting = false);
        return;
      }
      Navigator.pop(context, byteData.buffer.asUint8List());
    } catch (_) {
      if (!mounted) return;
      final t = Language.of(context);
      setState(() => _exporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Could not crop photo. Please try again.',
              'Hindi ma-crop ang larawan. Subukang muli.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final img = _decodedImage;

    return DemoPage(
      title: t('Move & Crop Photo', 'Ayusin at I-crop'),
      showBottomNav: false,
      back: _exporting ? null : () => Navigator.maybePop(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t(
              'Drag to move · Pinch or use buttons to zoom',
              'I-drag para igalaw · I-pinch o gamitin ang zoom',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xff0f172a),
                borderRadius: corners,
              ),
              clipBehavior: Clip.antiAlias,
              child: _decodeError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          t(
                            'Could not open this image. Try another photo.',
                            'Hindi mabuksan ang larawan. Gumamit ng iba.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                  : img == null
                  ? const Center(child: CircularProgressIndicator())
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final cropSize = math
                            .min(
                              constraints.maxWidth - 24,
                              constraints.maxHeight - 24,
                            )
                            .clamp(160.0, 360.0);
                        _ensureTransformForViewport(cropSize);

                        final imageW = img.width.toDouble();
                        final imageH = img.height.toDouble();
                        final coverScale = computeCoverScale(
                          imageWidth: imageW,
                          imageHeight: imageH,
                          viewportSize: cropSize,
                        );

                        return Center(
                          child: SizedBox(
                            key: const ValueKey('crop-viewport'),
                            width: cropSize,
                            height: cropSize,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRect(
                                  child: InteractiveViewer(
                                    key: const ValueKey('crop-interactive'),
                                    transformationController: _controller,
                                    constrained: false,
                                    boundaryMargin: EdgeInsets.zero,
                                    minScale: coverScale,
                                    maxScale: coverScale * kMaxProductPhotoZoom,
                                    onInteractionEnd: (_) =>
                                        _clampCurrentTransform(),
                                    child: SizedBox(
                                      width: imageW,
                                      height: imageH,
                                      child: RawImage(
                                        image: img,
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                                ),
                                IgnorePointer(
                                  child: CustomPaint(
                                    painter: _CropGuidePainter(
                                      accent: c.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('crop-zoom-out'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: img == null || _exporting
                      ? null
                      : () => _stepZoom(0.8),
                  icon: const Icon(Icons.zoom_out, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(t('Zoom −', 'Liit'), maxLines: 1),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('crop-reset'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: img == null || _exporting || _viewportSize == null
                      ? null
                      : () => _resetTransform(_viewportSize!),
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(t('Reset', 'I-reset'), maxLines: 1),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('crop-zoom-in'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: img == null || _exporting
                      ? null
                      : () => _stepZoom(1.25),
                  icon: const Icon(Icons.zoom_in, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(t('Zoom +', 'Laki'), maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('crop-cancel'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 52),
                    ),
                    onPressed: _exporting ? null : () => Navigator.pop(context),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(t('Cancel', 'Kanselahin'), maxLines: 1),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    key: const ValueKey('crop-confirm'),
                    onPressed: img == null || _exporting ? null : _confirmCrop,
                    icon: _exporting
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: c.onPrimary,
                            ),
                          )
                        : const Icon(Icons.crop),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _exporting
                            ? t('Saving...', 'Sine-save...')
                            : t('Use Photo', 'Gamitin'),
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CropGuidePainter extends CustomPainter {
  const _CropGuidePainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Subtle 3x3 alignment grid.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1;
    for (var i = 1; i <= 2; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }

    // Subtle circular preview ring matching ProductAvatar.
    final circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(rect.center, size.shortestSide / 2 - 1, circlePaint);

    // Outer frame border.
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRect(rect.deflate(0.75), borderPaint);

    // Emerald corner handles.
    final cornerPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    const len = 22.0;
    const pad = 2.0;
    // Top-left
    canvas.drawLine(
      const Offset(pad, pad + len),
      const Offset(pad, pad),
      cornerPaint,
    );
    canvas.drawLine(
      const Offset(pad, pad),
      const Offset(pad + len, pad),
      cornerPaint,
    );
    // Top-right
    canvas.drawLine(
      Offset(size.width - pad - len, pad),
      Offset(size.width - pad, pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(size.width - pad, pad + len),
      cornerPaint,
    );
    // Bottom-left
    canvas.drawLine(
      Offset(pad, size.height - pad - len),
      Offset(pad, size.height - pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(pad, size.height - pad),
      Offset(pad + len, size.height - pad),
      cornerPaint,
    );
    // Bottom-right
    canvas.drawLine(
      Offset(size.width - pad - len, size.height - pad),
      Offset(size.width - pad, size.height - pad),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(size.width - pad, size.height - pad - len),
      Offset(size.width - pad, size.height - pad),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(_CropGuidePainter oldDelegate) =>
      oldDelegate.accent != accent;
}

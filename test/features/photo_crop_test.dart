import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/features/catalog/domain/photo_crop.dart';

void main() {
  test('computeCoverScale covers square viewport for landscape, portrait, and square images', () {
    expect(
      computeCoverScale(imageWidth: 1000, imageHeight: 500, viewportSize: 300),
      closeTo(0.6, 1e-6),
    );
    expect(
      computeCoverScale(imageWidth: 600, imageHeight: 1200, viewportSize: 300),
      closeTo(0.5, 1e-6),
    );
    expect(
      computeCoverScale(imageWidth: 800, imageHeight: 800, viewportSize: 200),
      closeTo(0.25, 1e-6),
    );
  });

  test('computeInitialCoverMatrix centers landscape and portrait images', () {
    // 1000x500 in 300x300 viewport -> scale = 0.6, scaled size = 600x300 -> tx = -150, ty = 0
    final landscape = computeInitialCoverMatrix(
      imageWidth: 1000,
      imageHeight: 500,
      viewportSize: 300,
    );
    final landscapeRect = computeSourceCropRect(
      transform: landscape,
      imageWidth: 1000,
      imageHeight: 500,
      viewportSize: 300,
    );
    expect(landscapeRect.left, closeTo(250, 1e-4));
    expect(landscapeRect.top, closeTo(0, 1e-4));
    expect(landscapeRect.width, closeTo(500, 1e-4));
    expect(landscapeRect.height, closeTo(500, 1e-4));

    // 500x1000 in 300x300 viewport -> scale = 0.6, scaled size = 300x600 -> tx = 0, ty = -150
    final portrait = computeInitialCoverMatrix(
      imageWidth: 500,
      imageHeight: 1000,
      viewportSize: 300,
    );
    final portraitRect = computeSourceCropRect(
      transform: portrait,
      imageWidth: 500,
      imageHeight: 1000,
      viewportSize: 300,
    );
    expect(portraitRect.left, closeTo(0, 1e-4));
    expect(portraitRect.top, closeTo(250, 1e-4));
    expect(portraitRect.width, closeTo(500, 1e-4));
    expect(portraitRect.height, closeTo(500, 1e-4));
  });

  test('clampCropTransform prevents dragging past image edges', () {
    // 1000x500 in 300x300 viewport, scale = 0.6 -> valid tx in [-300, 0], ty == 0
    final tooRight = buildCropMatrix(scale: 0.6, tx: 120, ty: 40);
    final clampedRight = clampCropTransform(
      transform: tooRight,
      imageWidth: 1000,
      imageHeight: 500,
      viewportSize: 300,
    );
    expect(clampedRight.storage[12], closeTo(0, 1e-6));
    expect(clampedRight.storage[13], closeTo(0, 1e-6));

    final tooLeft = buildCropMatrix(scale: 0.6, tx: -900, ty: -50);
    final clampedLeft = clampCropTransform(
      transform: tooLeft,
      imageWidth: 1000,
      imageHeight: 500,
      viewportSize: 300,
    );
    expect(clampedLeft.storage[12], closeTo(-300, 1e-6));
    expect(clampedLeft.storage[13], closeTo(0, 1e-6));
  });

  test('zoomTransformAroundCenter zooms around viewport center and respects maxZoom', () {
    final initial = computeInitialCoverMatrix(
      imageWidth: 1000,
      imageHeight: 1000,
      viewportSize: 200,
    );
    // Zoom in 2x -> crop rect shrinks from 1000x1000 to centered 500x500
    final zoomed2x = zoomTransformAroundCenter(
      current: initial,
      scaleFactor: 2.0,
      imageWidth: 1000,
      imageHeight: 1000,
      viewportSize: 200,
    );
    final rect2x = computeSourceCropRect(
      transform: zoomed2x,
      imageWidth: 1000,
      imageHeight: 1000,
      viewportSize: 200,
    );
    expect(rect2x, equals(const Rect.fromLTRB(250, 250, 750, 750)));

    // Extreme zoom clamps to kMaxProductPhotoZoom (4x -> 250x250 centered)
    final overZoomed = zoomTransformAroundCenter(
      current: zoomed2x,
      scaleFactor: 10.0,
      imageWidth: 1000,
      imageHeight: 1000,
      viewportSize: 200,
    );
    final rectMax = computeSourceCropRect(
      transform: overZoomed,
      imageWidth: 1000,
      imageHeight: 1000,
      viewportSize: 200,
    );
    expect(rectMax.width, closeTo(250, 1e-4));
    expect(rectMax.height, closeTo(250, 1e-4));
    expect(rectMax.center.dx, closeTo(500, 1e-4));
    expect(rectMax.center.dy, closeTo(500, 1e-4));
  });
}

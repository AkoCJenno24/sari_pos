import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/rendering.dart' show Matrix4;

/// Maximum zoom multiplier relative to the initial cover scale.
const double kMaxProductPhotoZoom = 4.0;

/// Output square dimension in pixels for cropped product photos.
const int kCroppedProductPhotoSize = 512;

/// Returns the minimum uniform scale factor so an image of
/// [imageWidth] x [imageHeight] completely covers a square viewport of
/// [viewportSize] x [viewportSize].
double computeCoverScale({
  required double imageWidth,
  required double imageHeight,
  required double viewportSize,
}) {
  if (imageWidth <= 0 || imageHeight <= 0 || viewportSize <= 0) return 1.0;
  return math.max(viewportSize / imageWidth, viewportSize / imageHeight);
}

/// Builds a uniform 2D scale + translation [Matrix4] with no deprecation
/// warnings across vector_math versions.
Matrix4 buildCropMatrix({
  required double scale,
  required double tx,
  required double ty,
}) => Matrix4.diagonal3Values(scale, scale, 1.0)..setTranslationRaw(tx, ty, 0);

/// Returns the initial [Matrix4] that scales the image to cover the square
/// viewport and centers it horizontally and vertically.
Matrix4 computeInitialCoverMatrix({
  required double imageWidth,
  required double imageHeight,
  required double viewportSize,
}) {
  final scale = computeCoverScale(
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    viewportSize: viewportSize,
  );
  final tx = (viewportSize - imageWidth * scale) / 2.0;
  final ty = (viewportSize - imageHeight * scale) / 2.0;
  return buildCropMatrix(scale: scale, tx: tx, ty: ty);
}

/// Clamps [transform] so its scale stays within `[coverScale, coverScale * maxZoom]`
/// and its translation keeps the image covering the entire square viewport
/// without exposing empty borders.
Matrix4 clampCropTransform({
  required Matrix4 transform,
  required double imageWidth,
  required double imageHeight,
  required double viewportSize,
  double maxZoom = kMaxProductPhotoZoom,
}) {
  final coverScale = computeCoverScale(
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    viewportSize: viewportSize,
  );
  final rawScale = transform.storage[0];
  final scale = (rawScale.isFinite && rawScale > 0 ? rawScale : coverScale)
      .clamp(coverScale, coverScale * maxZoom);

  final minTx = math.min(0.0, viewportSize - imageWidth * scale);
  final minTy = math.min(0.0, viewportSize - imageHeight * scale);
  final tx = transform.storage[12].clamp(minTx, 0.0);
  final ty = transform.storage[13].clamp(minTy, 0.0);

  return buildCropMatrix(scale: scale, tx: tx, ty: ty);
}

/// Zooms [current] by [scaleFactor] around the center of the square viewport
/// and clamps the result within valid crop bounds.
Matrix4 zoomTransformAroundCenter({
  required Matrix4 current,
  required double scaleFactor,
  required double imageWidth,
  required double imageHeight,
  required double viewportSize,
  double maxZoom = kMaxProductPhotoZoom,
}) {
  final clamped = clampCropTransform(
    transform: current,
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    viewportSize: viewportSize,
    maxZoom: maxZoom,
  );
  final coverScale = computeCoverScale(
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    viewportSize: viewportSize,
  );
  final s0 = clamped.storage[0];
  final tx0 = clamped.storage[12];
  final ty0 = clamped.storage[13];

  final cx = viewportSize / 2.0;
  final cy = viewportSize / 2.0;
  final ix = (cx - tx0) / s0;
  final iy = (cy - ty0) / s0;

  final s1 = (s0 * scaleFactor).clamp(coverScale, coverScale * maxZoom);
  final tx1 = cx - ix * s1;
  final ty1 = cy - iy * s1;

  return clampCropTransform(
    transform: buildCropMatrix(scale: s1, tx: tx1, ty: ty1),
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    viewportSize: viewportSize,
    maxZoom: maxZoom,
  );
}

/// Maps the square viewport `[0, viewportSize]^2` through the inverse of
/// [transform] into exact source-image pixel coordinates, safely clamped to
/// `[0, imageWidth] x [0, imageHeight]`.
Rect computeSourceCropRect({
  required Matrix4 transform,
  required double imageWidth,
  required double imageHeight,
  required double viewportSize,
}) {
  if (imageWidth <= 0 || imageHeight <= 0 || viewportSize <= 0) {
    return Rect.zero;
  }
  final clamped = clampCropTransform(
    transform: transform,
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    viewportSize: viewportSize,
  );
  final scale = clamped.storage[0];
  final tx = clamped.storage[12];
  final ty = clamped.storage[13];

  final left = (-tx / scale).clamp(0.0, imageWidth);
  final top = (-ty / scale).clamp(0.0, imageHeight);
  final right = ((viewportSize - tx) / scale).clamp(left, imageWidth);
  final bottom = ((viewportSize - ty) / scale).clamp(top, imageHeight);

  return Rect.fromLTRB(left, top, right, bottom);
}

@immutable
class CropZoomState {
  const CropZoomState({
    required this.scale,
    required this.minScale,
    required this.maxScale,
  });

  final double scale;
  final double minScale;
  final double maxScale;

  bool get canZoomOut => scale > minScale + 0.001;
  bool get canZoomIn => scale < maxScale - 0.001;
}

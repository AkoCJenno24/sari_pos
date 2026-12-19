import 'dart:typed_data';

import 'product_photo_picker_native.dart'
    if (dart.library.html) 'product_photo_picker_web.dart';

enum PhotoSource { camera, gallery }

/// Injectable product photo picker so tests stay deterministic and offline.
abstract interface class ProductPhotoPicker {
  /// Picks an image from [source] and returns its raw bytes so the UI can let
  /// the user move, zoom, and crop before saving. Returns `null` if cancelled
  /// or if this picker only supports direct [pickAndSave].
  Future<Uint8List?> pickImageBytes(PhotoSource source);

  /// Saves cropped image [bytes] to local storage and returns its `file:<path>`
  /// key, or `null` if unavailable.
  Future<String?> saveImageBytes(Uint8List bytes);

  /// Direct pick-and-save fallback.
  Future<String?> pickAndSave(PhotoSource source);
}

class UnavailableProductPhotoPicker implements ProductPhotoPicker {
  const UnavailableProductPhotoPicker();

  @override
  Future<Uint8List?> pickImageBytes(PhotoSource source) async => null;

  @override
  Future<String?> saveImageBytes(Uint8List bytes) async => null;

  @override
  Future<String?> pickAndSave(PhotoSource source) async => null;
}

ProductPhotoPicker createDefaultProductPhotoPicker() =>
    createPlatformProductPhotoPicker();

Future<void> deleteLocalProductPhoto(String? imageKey) =>
    deletePlatformLocalProductPhoto(imageKey);

Future<void> clearAllLocalProductPhotos() =>
    clearAllPlatformLocalProductPhotos();

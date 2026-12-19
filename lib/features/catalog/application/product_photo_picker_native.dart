import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'product_photo_picker.dart';

ProductPhotoPicker createPlatformProductPhotoPicker() =>
    NativeProductPhotoPicker();

Future<void> deletePlatformLocalProductPhoto(String? imageKey) async {
  if (imageKey == null || !imageKey.startsWith('file:')) return;
  try {
    final filePath = imageKey.substring('file:'.length);
    if (!filePath.contains('product_photos')) return;
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {
    // Best-effort local photo cleanup.
  }
}

Future<void> clearAllPlatformLocalProductPhotos() async {
  try {
    final docs = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(docs.path, 'product_photos'));
    if (await photosDir.exists()) {
      await photosDir.delete(recursive: true);
    }
  } catch (_) {
    // Best-effort local photo cleanup (e.g., unit tests without path_provider).
  }
}

class NativeProductPhotoPicker implements ProductPhotoPicker {
  NativeProductPhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  static const _ids = Uuid();

  Future<Directory> _ensurePhotosDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(docs.path, 'product_photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    return photosDir;
  }

  @override
  Future<Uint8List?> pickImageBytes(PhotoSource source) async {
    final picked = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 88,
    );
    if (picked == null) return null;
    return picked.readAsBytes();
  }

  @override
  Future<String?> saveImageBytes(Uint8List bytes) async {
    final photosDir = await _ensurePhotosDir();
    final destPath = p.join(photosDir.path, '${_ids.v4()}.png');
    await File(destPath).writeAsBytes(bytes, flush: true);
    return 'file:$destPath';
  }

  @override
  Future<String?> pickAndSave(PhotoSource source) async {
    final picked = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 82,
    );
    if (picked == null) return null;

    final photosDir = await _ensurePhotosDir();
    final destPath = p.join(photosDir.path, '${_ids.v4()}.jpg');
    await File(picked.path).copy(destPath);
    return 'file:$destPath';
  }
}

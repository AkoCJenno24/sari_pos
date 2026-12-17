import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'product_photo_picker.dart';

ProductPhotoPicker createPlatformProductPhotoPicker() =>
    NativeProductPhotoPicker();

class NativeProductPhotoPicker implements ProductPhotoPicker {
  NativeProductPhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  static const _ids = Uuid();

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

    final docs = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(docs.path, 'product_photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    final destPath = p.join(photosDir.path, '${_ids.v4()}.jpg');
    await File(picked.path).copy(destPath);
    return 'file:$destPath';
  }
}

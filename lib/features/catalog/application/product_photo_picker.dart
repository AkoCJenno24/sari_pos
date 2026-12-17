import 'product_photo_picker_native.dart'
    if (dart.library.html) 'product_photo_picker_web.dart';

enum PhotoSource { camera, gallery }

/// Injectable product photo picker so tests stay deterministic and offline.
abstract interface class ProductPhotoPicker {
  Future<String?> pickAndSave(PhotoSource source);
}

class UnavailableProductPhotoPicker implements ProductPhotoPicker {
  const UnavailableProductPhotoPicker();

  @override
  Future<String?> pickAndSave(PhotoSource source) async => null;
}

ProductPhotoPicker createDefaultProductPhotoPicker() =>
    createPlatformProductPhotoPicker();

import 'product_photo_picker.dart';

ProductPhotoPicker createPlatformProductPhotoPicker() =>
    const UnavailableProductPhotoPicker();

Future<void> deletePlatformLocalProductPhoto(String? imageKey) async {}

Future<void> clearAllPlatformLocalProductPhotos() async {}

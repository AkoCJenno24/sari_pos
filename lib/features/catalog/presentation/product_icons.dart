import 'package:flutter/material.dart';

import '../../../app/design.dart';
import 'product_photo_image_native.dart'
    if (dart.library.html) 'product_photo_image_web.dart';

const String kProductPhotoPrefix = 'file:';

bool isProductPhotoKey(String? key) =>
    key != null &&
    key.startsWith(kProductPhotoPrefix) &&
    key.length > kProductPhotoPrefix.length;

String? productPhotoPath(String? key) =>
    isProductPhotoKey(key) ? key!.substring(kProductPhotoPrefix.length) : null;

String productIconLabel(String key, String Function(String, String) t) =>
    switch (key) {
      'coffee' => t('Coffee', 'Kape'),
      'soap' => t('Soap', 'Sabon'),
      'drink' => t('Drink', 'Inumin'),
      'snack' => t('Snack', 'Meryenda'),
      'canned' => t('Canned', 'De-lata'),
      _ => t('Grocery', 'Grocery'),
    };

({IconData icon, Color fg, Color bg}) productVisual(
  String? key, {
  bool dark = false,
}) {
  final (IconData icon, String paletteKey) = switch (key) {
    'coffee' => (Icons.coffee, 'amber'),
    'soap' => (Icons.soap_outlined, 'violet'),
    'drink' => (Icons.local_drink_outlined, 'sky'),
    'snack' => (Icons.cookie_outlined, 'amber'),
    'canned' => (Icons.inventory_2_outlined, 'orange'),
    _ => (Icons.shopping_bag_outlined, 'emerald'),
  };
  final palette = sariCategoryPalette(paletteKey, dark: dark);
  return (icon: icon, fg: palette.fg, bg: palette.bg);
}

/// Renders a product's local photo when available, or gracefully falls back to
/// its colored category icon (including on Web or after cross-device restore).
class ProductAvatar extends StatelessWidget {
  const ProductAvatar({
    super.key,
    required this.imageKey,
    this.radius = 24,
    this.iconSize,
  });

  final String? imageKey;
  final double radius;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final path = productPhotoPath(imageKey);
    if (path != null) {
      final img = buildLocalProductPhoto(path, size: radius * 2);
      if (img != null) {
        return ClipOval(
          child: SizedBox(width: radius * 2, height: radius * 2, child: img),
        );
      }
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    final visual = productVisual(imageKey, dark: dark);
    return CircleAvatar(
      backgroundColor: visual.bg,
      radius: radius,
      child: Icon(visual.icon, color: visual.fg, size: iconSize ?? radius + 4),
    );
  }
}

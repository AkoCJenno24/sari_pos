import 'package:flutter/material.dart';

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
}) => switch (key) {
  'coffee' => (
    icon: Icons.coffee,
    fg: dark ? const Color(0xfffcd34d) : const Color(0xffb45309),
    bg: dark ? const Color(0x6692400e) : const Color(0xfffef3c7),
  ),
  'soap' => (
    icon: Icons.soap_outlined,
    fg: dark ? const Color(0xffc4b5fd) : const Color(0xff7c3aed),
    bg: dark ? const Color(0x665b21b6) : const Color(0xffede9fe),
  ),
  'drink' => (
    icon: Icons.local_drink_outlined,
    fg: dark ? const Color(0xff7dd3fc) : const Color(0xff0284c7),
    bg: dark ? const Color(0x66075985) : const Color(0xffe0f2fe),
  ),
  'snack' => (
    icon: Icons.cookie_outlined,
    fg: dark ? const Color(0xfffbbf24) : const Color(0xffd97706),
    bg: dark ? const Color(0x6692400e) : const Color(0xfffef3c7),
  ),
  'canned' => (
    icon: Icons.inventory_2_outlined,
    fg: dark ? const Color(0xfffdba74) : const Color(0xffea580c),
    bg: dark ? const Color(0x669a3412) : const Color(0xffffedd5),
  ),
  _ => (
    icon: Icons.shopping_bag_outlined,
    fg: dark ? const Color(0xff6ee7b7) : const Color(0xff059669),
    bg: dark ? const Color(0x66065f46) : const Color(0xffdcfce7),
  ),
};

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

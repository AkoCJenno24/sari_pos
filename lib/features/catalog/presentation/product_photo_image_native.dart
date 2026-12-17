import 'dart:io';

import 'package:material_ui/material_ui.dart';

Widget? buildLocalProductPhoto(String path, {required double size}) {
  final file = File(path);
  if (!file.existsSync()) return null;
  return Image.file(
    file,
    width: size,
    height: size,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  );
}

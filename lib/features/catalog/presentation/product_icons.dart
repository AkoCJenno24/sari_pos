import 'package:material_ui/material_ui.dart';

({IconData icon, Color fg, Color bg}) productVisual(String? key) =>
    switch (key) {
      'coffee' => (
        icon: Icons.coffee,
        fg: const Color(0xff86451d),
        bg: const Color(0xffffedc2),
      ),
      'soap' => (
        icon: Icons.soap_outlined,
        fg: const Color(0xff265e94),
        bg: const Color(0xffdfedff),
      ),
      'drink' => (
        icon: Icons.local_drink_outlined,
        fg: const Color(0xff0b6b6b),
        bg: const Color(0xffd7f5f2),
      ),
      'snack' => (
        icon: Icons.cookie_outlined,
        fg: const Color(0xff9a5200),
        bg: const Color(0xffffeccf),
      ),
      'canned' => (
        icon: Icons.inventory_2_outlined,
        fg: const Color(0xff5b3e96),
        bg: const Color(0xffebe4ff),
      ),
      _ => (
        icon: Icons.shopping_bag_outlined,
        fg: const Color(0xff103f37),
        bg: const Color(0xffdaf4e7),
      ),
    };

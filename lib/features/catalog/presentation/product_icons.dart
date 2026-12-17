import 'package:material_ui/material_ui.dart';

({IconData icon, Color fg, Color bg}) productVisual(String? key) =>
    switch (key) {
      'coffee' => (
        icon: Icons.coffee,
        fg: const Color(0xffb45309),
        bg: const Color(0xfffef3c7),
      ),
      'soap' => (
        icon: Icons.soap_outlined,
        fg: const Color(0xff7c3aed),
        bg: const Color(0xffede9fe),
      ),
      'drink' => (
        icon: Icons.local_drink_outlined,
        fg: const Color(0xff0284c7),
        bg: const Color(0xffe0f2fe),
      ),
      'snack' => (
        icon: Icons.cookie_outlined,
        fg: const Color(0xffd97706),
        bg: const Color(0xfffef3c7),
      ),
      'canned' => (
        icon: Icons.inventory_2_outlined,
        fg: const Color(0xffea580c),
        bg: const Color(0xffffedd5),
      ),
      _ => (
        icon: Icons.shopping_bag_outlined,
        fg: const Color(0xff059669),
        bg: const Color(0xffdcfce7),
      ),
    };

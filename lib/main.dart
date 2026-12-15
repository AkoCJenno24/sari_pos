import 'package:material_ui/material_ui.dart';

import 'app/design.dart';
import 'features/catalog/application/barcode_scanner.dart';
import 'features/checkout/application/checkout.dart';
import 'features/dashboard/dashboard.dart';
import 'l10n/language.dart';
import 'infrastructure/database/open_web.dart'
    if (dart.library.io) 'infrastructure/database/open_native.dart';
import 'features/checkout/application/sale_store.dart';

void main() => runApp(SariPos(store: openStore()));

class SariPos extends StatefulWidget {
  const SariPos({super.key, this.store, this.scanner});
  final SaleStore? store;
  final BarcodeScanner? scanner;
  @override
  State<SariPos> createState() => _SariPosState();
}

class _SariPosState extends State<SariPos> {
  late final checkout = Checkout(widget.store);
  bool filipino = false;
  @override
  void dispose() {
    checkout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sari POS',
    debugShowCheckedModeBanner: false,
    theme: theme,
    builder: (context, child) => Language(
      filipino: filipino,
      toggle: () => setState(() => filipino = !filipino),
      child: child!,
    ),
    home: Dashboard(
      checkout,
      scanner: widget.scanner ?? const OfflineBarcodeScanner(),
    ),
  );
}

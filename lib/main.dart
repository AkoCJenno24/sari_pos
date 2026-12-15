import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/design.dart';
import 'features/auth/presentation/auth_gate.dart';
import 'features/catalog/application/barcode_scanner.dart';
import 'features/catalog/application/native_barcode_scanner.dart';
import 'features/checkout/application/checkout.dart';
import 'features/checkout/application/sale_store.dart';
import 'features/cloud/application/cloud_gateway.dart';
import 'features/security/application/native_biometric_authenticator.dart';
import 'features/security/domain/owner_lock.dart';
import 'infrastructure/database/open_native.dart'
    if (dart.library.html) 'infrastructure/database/open_web.dart';
import 'infrastructure/supabase/supabase_cloud_gateway.dart';
import 'infrastructure/supabase/supabase_config.dart';
import 'l10n/language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  CloudGateway? cloudGateway;
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
      cloudGateway = SupabaseCloudGateway(Supabase.instance.client);
    } catch (_) {
      // Offline-first: app startup must succeed even when cloud init fails.
    }
  }
  runApp(
    SariPos(
      store: openStore(),
      scanner: const NativeBarcodeScanner(),
      biometric: NativeBiometricAuthenticator(),
      cloudGateway: cloudGateway,
      requireAuth: true,
    ),
  );
}

class SariPos extends StatefulWidget {
  const SariPos({
    super.key,
    this.store,
    this.scanner,
    this.biometric,
    this.cloudGateway,
    this.initialFilipino = false,
    this.requireAuth = false,
  });
  final SaleStore? store;
  final BarcodeScanner? scanner;
  final BiometricAuthenticator? biometric;
  final CloudGateway? cloudGateway;
  final bool initialFilipino;
  final bool requireAuth;
  @override
  State<SariPos> createState() => _SariPosState();
}

class _SariPosState extends State<SariPos> {
  late final checkout = Checkout(widget.store);
  late bool filipino = widget.initialFilipino;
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
    home: AuthGate(
      checkout: checkout,
      scanner: widget.scanner ?? const OfflineBarcodeScanner(),
      biometric: widget.biometric ?? const UnavailableBiometricAuthenticator(),
      cloudGateway: widget.cloudGateway,
      requireAuth: widget.requireAuth,
    ),
  );
}

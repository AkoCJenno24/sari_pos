import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/design.dart';
import 'core/theme_prefs_native.dart'
    if (dart.library.html) 'core/theme_prefs_web.dart';
import 'features/auth/presentation/auth_gate.dart';
import 'features/catalog/application/barcode_scanner.dart';
import 'features/catalog/application/native_barcode_scanner.dart';
import 'features/checkout/application/checkout.dart';
import 'features/checkout/application/sale_store.dart';
import 'features/cloud/application/billing_service.dart';
import 'features/cloud/application/cloud_gateway.dart';
import 'features/cloud/application/play_billing_service.dart';
import 'features/security/application/native_biometric_authenticator.dart';
import 'features/security/domain/owner_lock.dart';
import 'infrastructure/database/open_native.dart'
    if (dart.library.html) 'infrastructure/database/open_web.dart';
import 'infrastructure/supabase/supabase_cloud_gateway.dart';
import 'infrastructure/supabase/supabase_config.dart';
import 'l10n/language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint('SariPOS FlutterError: ${details.exceptionAsString()}');
    }
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('SariPOS PlatformError: $error');
    }
    return true;
  };
  CloudGateway cloudGateway = const UnavailableCloudGateway();
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
      cloudGateway = SupabaseCloudGateway(Supabase.instance.client);
    } catch (_) {
      // Offline-first: app startup must succeed even when cloud init fails,
      // while failing closed on cloud actions instead of mocking accounts.
    }
  }
  appBillingService = PlayBillingService();
  final savedDarkMode = await loadDarkModePreference();
  final savedFilipino = await loadFilipinoPreference();
  runApp(
    SariPos(
      store: openStore(),
      scanner: const NativeBarcodeScanner(),
      biometric: NativeBiometricAuthenticator(),
      cloudGateway: cloudGateway,
      initialFilipino: savedFilipino ?? false,
      initialDarkMode: savedDarkMode,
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
    this.initialDarkMode,
    this.requireAuth = false,
  });
  final SaleStore? store;
  final BarcodeScanner? scanner;
  final BiometricAuthenticator? biometric;
  final CloudGateway? cloudGateway;
  final bool initialFilipino;
  final bool? initialDarkMode;
  final bool requireAuth;
  @override
  State<SariPos> createState() => _SariPosState();
}

class _SariPosState extends State<SariPos> {
  late final checkout = Checkout(widget.store);
  late final navController = GlobalNavController();
  late bool filipino = widget.initialFilipino;
  late bool? darkMode = widget.initialDarkMode;
  @override
  void dispose() {
    checkout.dispose();
    navController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sari POS',
    restorationScopeId: 'sari_pos',
    debugShowCheckedModeBanner: false,
    theme: lightTheme,
    darkTheme: darkTheme,
    themeMode: darkMode == null
        ? ThemeMode.system
        : (darkMode! ? ThemeMode.dark : ThemeMode.light),
    builder: (context, child) {
      final effectiveDark =
          darkMode ??
          (MediaQuery.platformBrightnessOf(context) == Brightness.dark);
      return GlobalNavScope(
        controller: navController,
        child: AppThemeMode(
          darkMode: effectiveDark,
          toggle: () {
            final next = !effectiveDark;
            setState(() => darkMode = next);
            saveDarkModePreference(next);
          },
          child: Language(
            filipino: filipino,
            toggle: () {
              final next = !filipino;
              setState(() => filipino = next);
              saveFilipinoPreference(next);
            },
            child: child!,
          ),
        ),
      );
    },
    home: AuthGate(
      checkout: checkout,
      scanner: widget.scanner ?? const OfflineBarcodeScanner(),
      biometric: widget.biometric ?? const UnavailableBiometricAuthenticator(),
      cloudGateway: widget.cloudGateway,
      requireAuth: widget.requireAuth,
    ),
  );
}

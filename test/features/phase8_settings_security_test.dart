import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/security/domain/owner_lock.dart';
import 'package:sari_pos/features/security/presentation/owner_lock_page.dart';
import 'package:sari_pos/features/settings/presentation/settings_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart';
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';

void main() {
  testWidgets(
    'Phase 8 SettingsPage displays grouped sections, live plan/backup/lock status, and language/theme toggles',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);
      final gateway = SimulatedCloudGateway();

      await store.registerOnlineAccount(
        gateway: gateway,
        email: 'owner@tindahan.ph',
        storeName: 'Tindahan ni Nena',
        password: 'Password123!',
      );
      await store.completeStoreSetup(gateway: gateway);
      await store.addProduct(
        const NewProductInput(name: 'Coffee', price: 1300, tracked: false),
      );

      var filipino = false;
      var darkMode = false;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => AppThemeMode(
            darkMode: darkMode,
            toggle: () => setState(() => darkMode = !darkMode),
            child: Language(
              filipino: filipino,
              toggle: () => setState(() => filipino = !filipino),
              child: MaterialApp(
                theme: darkMode ? darkTheme : lightTheme,
                home: SettingsPage(
                  store,
                  gateway: gateway,
                  biometric: const UnavailableBiometricAuthenticator(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('settings-status-summary')),
        findsOneWidget,
      );
      expect(find.text('Current Status'), findsOneWidget);
      expect(find.text('Tindahan ni Nena'), findsOneWidget);
      expect(find.text('Lock OFF'), findsOneWidget);
      expect(find.textContaining('pending'), findsWidgets);

      // Scroll to Preferences and toggle Filipino + Dark mode.
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-dark-mode-toggle')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-language-toggle')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-language-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Kasalukuyang wika: Filipino'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('settings-dark-mode-toggle')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-dark-mode-toggle')));
      await tester.pumpAndSettle();
      expect(darkMode, isTrue);
    },
  );

  testWidgets(
    'Phase 8 OwnerLockOverlay protects store details, counts down attempts, and unlocks offline',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final cfg = OwnerLockConfig(
        enabled: true,
        pinSalt: 'p8-salt',
        pinHash: hashPin('2468', 'p8-salt'),
      );
      var unlocked = false;

      await tester.pumpWidget(
        Language(
          filipino: false,
          toggle: () {},
          child: MaterialApp(
            theme: lightTheme,
            home: OwnerLockOverlay(
              config: cfg,
              biometric: const UnavailableBiometricAuthenticator(),
              onUnlocked: () => unlocked = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('unlock-offline-note')), findsOneWidget);
      expect(find.text('App Locked'), findsOneWidget);

      // Wrong PIN keeps records hidden and shows remaining attempts.
      await tester.enterText(
        find.byKey(const ValueKey('unlock-pin-field')),
        '0000',
      );
      await tester.tap(find.byKey(const ValueKey('unlock-pin-button')));
      await tester.pumpAndSettle();
      expect(unlocked, isFalse);
      expect(find.textContaining('4 attempts left'), findsOneWidget);

      // Correct PIN unlocks offline.
      await tester.enterText(
        find.byKey(const ValueKey('unlock-pin-field')),
        '2468',
      );
      await tester.tap(find.byKey(const ValueKey('unlock-pin-button')));
      await tester.pumpAndSettle();
      expect(unlocked, isTrue);
    },
  );
}

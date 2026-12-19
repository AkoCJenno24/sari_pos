import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/presentation/inventory_page.dart';
import 'package:sari_pos/features/catalog/presentation/products_page.dart';
import 'package:sari_pos/features/security/domain/owner_lock.dart';
import 'package:sari_pos/features/security/presentation/owner_lock_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart'
    hide Product, Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';

Widget _wrapAccessible(
  Widget child, {
  bool darkMode = false,
  double textScale = 1.0,
}) => MaterialApp(
  theme: lightTheme,
  darkTheme: darkTheme,
  themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
  builder: (context, home) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: Language(filipino: false, toggle: () {}, child: home!),
  ),
  home: child,
);

void main() {
  testWidgets(
    'AUD-015 & AUD-025: ProductsPage & InventoryPage pass labeledTapTargetGuideline and 1.8x font scale without overflow',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);
      await store.addProduct(
        const NewProductInput(
          name: 'Coffee 3in1',
          price: 1300,
          tracked: true,
          openingStock: 2,
          lowStockThreshold: 5,
        ),
      );

      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _wrapAccessible(ProductsPage(store), textScale: 1.8),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.pumpWidget(
          _wrapAccessible(InventoryPage(store), darkMode: true, textScale: 1.8),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets(
    'AUD-005 & AUD-015: OwnerLockOverlay enforces 5-attempt lockout and passes semantics at 1.8x scale',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final cfg = OwnerLockConfig(
        enabled: true,
        pinSalt: 'lockout-salt',
        pinHash: hashPin('1234', 'lockout-salt'),
      );
      var unlocked = false;

      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _wrapAccessible(
            OwnerLockOverlay(
              config: cfg,
              biometric: const UnavailableBiometricAuthenticator(),
              onUnlocked: () => unlocked = true,
            ),
            textScale: 1.8,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        for (var i = 0; i < kMaxPinAttemptsBeforeLockout; i++) {
          await tester.enterText(
            find.byKey(const ValueKey('unlock-pin-field')),
            '9999',
          );
          await tester.tap(find.byKey(const ValueKey('unlock-pin-button')));
          await tester.pumpAndSettle();
        }
        expect(find.textContaining('Too many attempts'), findsOneWidget);

        // Even the correct PIN is blocked during lockout window.
        await tester.enterText(
          find.byKey(const ValueKey('unlock-pin-field')),
          '1234',
        );
        await tester.tap(find.byKey(const ValueKey('unlock-pin-button')));
        await tester.pumpAndSettle();
        expect(unlocked, isFalse);
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets(
    'OwnerLockSettingsPage verifies current PIN and disables lock cleanly without controller dispose error',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final store = LocalSales(db);
      addTearDown(store.close);

      await tester.pumpWidget(
        _wrapAccessible(
          OwnerLockSettingsPage(
            store,
            biometric: const UnavailableBiometricAuthenticator(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enable lock with PIN 1234.
      await tester.enterText(
        find.byKey(const ValueKey('setup-pin-field')),
        '1234',
      );
      await tester.tap(find.byKey(const ValueKey('enable-lock-button')));
      await tester.pumpAndSettle();
      expect(find.text('App lock is ON'), findsOneWidget);

      // Tap Disable App Lock -> wrong PIN blocked, correct PIN disables cleanly.
      await tester.tap(find.byKey(const ValueKey('disable-lock-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('verify-current-pin-field')),
        '9999',
      );
      await tester.tap(
        find.byKey(const ValueKey('confirm-current-pin-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Incorrect PIN.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('verify-current-pin-field')),
        '1234',
      );
      await tester.tap(
        find.byKey(const ValueKey('confirm-current-pin-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('App lock is OFF'), findsOneWidget);
      expect((await store.getOwnerLockConfig()).enabled, isFalse);
    },
  );
}

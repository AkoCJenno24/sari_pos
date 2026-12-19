import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/features/cloud/application/billing_service.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/cloud/domain/plan_entitlements.dart';
import 'package:sari_pos/features/cloud/presentation/subscription_plan_page.dart';
import 'package:sari_pos/infrastructure/database/database.dart'
    hide Product, Sale;
import 'package:sari_pos/infrastructure/database/local_sales.dart';
import 'package:sari_pos/l10n/language.dart';

Widget _wrapBilling(Widget child) => MaterialApp(
  theme: lightTheme,
  builder: (context, home) =>
      Language(filipino: false, toggle: () {}, child: home!),
  home: child,
);

void main() {
  testWidgets(
    'Play Billing upgrade verifies purchase token on server, activates Paid Premium, and completes purchase',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 18, 2, 0);
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      final gateway = SimulatedCloudGateway(online: true);
      await store.registerOnlineAccount(
        gateway: gateway,
        email: 'billing@saripos.ph',
        storeName: 'Billing Store',
        password: 'Password123',
      );
      await store.completeStoreSetup(gateway: gateway);

      final billing = SimulatedBillingService(
        nextPurchaseStatus: BillingPurchaseStatus.purchased,
        nextPurchaseToken: 'play-tok-123',
      );
      addTearDown(billing.dispose);

      await tester.pumpWidget(
        _wrapBilling(
          SubscriptionPlanPage(
            store,
            gateway: gateway,
            billingService: billing,
            clock: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Subscribe with Google Play'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('subscription-restore-purchases-button')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('subscription-manage-billing-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('subscription-manage-billing-button')),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 500));
      await tester.pumpAndSettle();

      expect(find.text('Sari POS Premium is now active!'), findsOneWidget);
      expect(billing.completedTokens, ['play-tok-123']);
      final ent = await store.getPlanEntitlement(isOnline: true);
      expect(ent.status, PlanStatus.paidActive);
    },
  );

  testWidgets(
    'Play Billing cancellation shows clear message without granting Premium',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = StoreDatabase(NativeDatabase.memory(), seedDemoData: false);
      final now = DateTime.utc(2026, 12, 18, 2, 0);
      final store = LocalSales(db, clock: () => now);
      addTearDown(store.close);

      final gateway = SimulatedCloudGateway(online: true);
      await store.registerOnlineAccount(
        gateway: gateway,
        email: 'cancel@saripos.ph',
        storeName: 'Cancel Store',
        password: 'Password123',
      );
      await store.completeStoreSetup(gateway: gateway);

      final billing = SimulatedBillingService(
        nextPurchaseStatus: BillingPurchaseStatus.canceled,
      );
      addTearDown(billing.dispose);

      await tester.pumpWidget(
        _wrapBilling(
          SubscriptionPlanPage(
            store,
            gateway: gateway,
            billingService: billing,
            clock: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('subscription-manage-billing-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('subscription-manage-billing-button')),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 500));
      await tester.pumpAndSettle();

      expect(find.text('Subscription checkout was cancelled.'), findsOneWidget);
      expect(billing.completedTokens, isEmpty);
      final ent = await store.getPlanEntitlement(isOnline: true);
      expect(ent.status, PlanStatus.trialActive);
    },
  );
}

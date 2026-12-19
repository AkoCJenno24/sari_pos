import 'dart:async';

/// Canonical Google Play / App Store subscription product identifier for
/// Sari POS Premium monthly billing.
const String kPlayMonthlyProductId = 'sari_pos_premium_monthly';

/// App-wide default [BillingService]; set to `PlayBillingService()` in
/// `main()` for production builds and kept [UnavailableBillingService] in tests.
BillingService appBillingService = const UnavailableBillingService();

enum BillingPurchaseStatus { purchased, restored, pending, canceled, error }

class BillingProductInfo {
  const BillingProductInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
  });

  final String id;
  final String title;
  final String description;
  final String priceLabel;
}

class BillingPurchaseEvent {
  const BillingPurchaseEvent({
    required this.productId,
    required this.status,
    this.purchaseToken,
    this.errorMessage,
    this.pendingComplete = false,
  });

  final String productId;
  final BillingPurchaseStatus status;
  final String? purchaseToken;
  final String? errorMessage;
  final bool pendingComplete;
}

/// Injectable in-app subscription billing interface so unit/widget tests remain
/// deterministic and offline while production builds use Google Play Billing.
abstract interface class BillingService {
  Future<bool> isAvailable();

  Future<BillingProductInfo?> fetchMonthlyProduct();

  Stream<BillingPurchaseEvent> get purchaseEvents;

  /// Starts a Play Store / App Store subscription purchase flow.
  /// Returns `true` if the store purchase sheet was launched.
  Future<bool> startMonthlyPurchase();

  /// Queries existing store subscriptions for restore.
  Future<void> restorePurchases();

  /// Acknowledges/completes a verified purchase with the store.
  Future<void> completePurchase(BillingPurchaseEvent event);
}

class UnavailableBillingService implements BillingService {
  const UnavailableBillingService();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<BillingProductInfo?> fetchMonthlyProduct() async => null;

  @override
  Stream<BillingPurchaseEvent> get purchaseEvents => const Stream.empty();

  @override
  Future<bool> startMonthlyPurchase() async => false;

  @override
  Future<void> restorePurchases() async {}

  @override
  Future<void> completePurchase(BillingPurchaseEvent event) async {}
}

/// Deterministic in-memory [BillingService] for automated tests.
class SimulatedBillingService implements BillingService {
  SimulatedBillingService({
    this.available = true,
    this.product = const BillingProductInfo(
      id: kPlayMonthlyProductId,
      title: 'Sari POS Premium (Monthly)',
      description: 'Automatic cloud backups, analytics, and full reports.',
      priceLabel: '₱99.00',
    ),
    this.nextPurchaseStatus = BillingPurchaseStatus.purchased,
    this.nextPurchaseToken = 'sim-play-token-1',
    this.restoreToken,
  });

  bool available;
  BillingProductInfo? product;
  BillingPurchaseStatus nextPurchaseStatus;
  String nextPurchaseToken;
  String? restoreToken;
  final List<String> completedTokens = [];

  final _controller = StreamController<BillingPurchaseEvent>.broadcast();

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<BillingProductInfo?> fetchMonthlyProduct() async =>
      available ? product : null;

  @override
  Stream<BillingPurchaseEvent> get purchaseEvents => _controller.stream;

  @override
  Future<bool> startMonthlyPurchase() async {
    if (!available || product == null) return false;
    scheduleMicrotask(() {
      if (_controller.isClosed) return;
      _controller.add(
        BillingPurchaseEvent(
          productId: product!.id,
          status: nextPurchaseStatus,
          purchaseToken:
              nextPurchaseStatus == BillingPurchaseStatus.purchased ||
                  nextPurchaseStatus == BillingPurchaseStatus.restored
              ? nextPurchaseToken
              : null,
          pendingComplete:
              nextPurchaseStatus == BillingPurchaseStatus.purchased ||
              nextPurchaseStatus == BillingPurchaseStatus.restored,
          errorMessage: nextPurchaseStatus == BillingPurchaseStatus.error
              ? 'Simulated billing error'
              : null,
        ),
      );
    });
    return true;
  }

  @override
  Future<void> restorePurchases() async {
    if (!available || restoreToken == null) return;
    scheduleMicrotask(() {
      if (_controller.isClosed) return;
      _controller.add(
        BillingPurchaseEvent(
          productId: kPlayMonthlyProductId,
          status: BillingPurchaseStatus.restored,
          purchaseToken: restoreToken,
          pendingComplete: true,
        ),
      );
    });
  }

  @override
  Future<void> completePurchase(BillingPurchaseEvent event) async {
    if (event.purchaseToken != null) {
      completedTokens.add(event.purchaseToken!);
    }
  }

  Future<void> dispose() => _controller.close();
}

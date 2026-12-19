import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'billing_service.dart';

/// Production Google Play / App Store billing service powered by
/// `in_app_purchase`. Never grants Premium locally on its own; tokens are
/// verified server-side via Supabase Edge Function `verify-play-purchase`.
class PlayBillingService implements BillingService {
  PlayBillingService({InAppPurchase? iap})
    : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;
  ProductDetails? _cachedMonthly;
  final Map<String, PurchaseDetails> _pendingByToken = {};

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<BillingProductInfo?> fetchMonthlyProduct() async {
    if (!await isAvailable()) return null;
    try {
      final response = await _iap.queryProductDetails({kPlayMonthlyProductId});
      if (response.productDetails.isEmpty) return null;
      final details = response.productDetails.first;
      _cachedMonthly = details;
      return BillingProductInfo(
        id: details.id,
        title: details.title,
        description: details.description,
        priceLabel: details.price,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<BillingPurchaseEvent> get purchaseEvents {
    if (kIsWeb) return const Stream.empty();
    try {
      return _iap.purchaseStream.expand((list) => list.map(_mapPurchase));
    } catch (_) {
      return const Stream.empty();
    }
  }

  BillingPurchaseEvent _mapPurchase(PurchaseDetails d) {
    final token = d.verificationData.serverVerificationData;
    if (d.pendingCompletePurchase && token.isNotEmpty) {
      _pendingByToken[token] = d;
    }
    final status = switch (d.status) {
      PurchaseStatus.purchased => BillingPurchaseStatus.purchased,
      PurchaseStatus.restored => BillingPurchaseStatus.restored,
      PurchaseStatus.pending => BillingPurchaseStatus.pending,
      PurchaseStatus.canceled => BillingPurchaseStatus.canceled,
      PurchaseStatus.error => BillingPurchaseStatus.error,
    };
    return BillingPurchaseEvent(
      productId: d.productID,
      status: status,
      purchaseToken: token.isEmpty ? null : token,
      errorMessage: d.error?.message,
      pendingComplete: d.pendingCompletePurchase,
    );
  }

  @override
  Future<bool> startMonthlyPurchase() async {
    if (!await isAvailable()) return false;
    var details = _cachedMonthly;
    if (details == null) {
      await fetchMonthlyProduct();
      details = _cachedMonthly;
    }
    if (details == null) return false;
    final param = PurchaseParam(productDetails: details);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  @override
  Future<void> restorePurchases() async {
    if (!await isAvailable()) return;
    await _iap.restorePurchases();
  }

  @override
  Future<void> completePurchase(BillingPurchaseEvent event) async {
    final token = event.purchaseToken;
    if (token == null) return;
    final raw = _pendingByToken.remove(token);
    if (raw != null && raw.pendingCompletePurchase) {
      await _iap.completePurchase(raw);
    }
  }
}

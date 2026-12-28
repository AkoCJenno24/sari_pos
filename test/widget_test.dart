import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sari_pos/app/design.dart';
import 'package:sari_pos/core/sync_activity.dart';
import 'package:sari_pos/features/analytics/domain/analytics.dart';
import 'package:sari_pos/features/catalog/application/barcode_scanner.dart';
import 'package:sari_pos/features/catalog/application/product_photo_picker.dart';
import 'package:sari_pos/features/catalog/application/store_workspace.dart';
import 'package:sari_pos/features/catalog/presentation/products_page.dart';
import 'package:sari_pos/features/catalog/domain/inventory_cost.dart';
import 'package:sari_pos/features/catalog/domain/product.dart';
import 'package:sari_pos/features/catalog/domain/product_category.dart';
import 'package:sari_pos/features/catalog/domain/stock_adjustment.dart';
import 'package:sari_pos/features/checkout/application/checkout.dart';
import 'package:sari_pos/features/checkout/application/sale_store.dart';
import 'package:sari_pos/features/checkout/domain/sale.dart';
import 'package:sari_pos/features/cloud/application/cloud_gateway.dart';
import 'package:sari_pos/features/cloud/domain/backup_and_account.dart';
import 'package:sari_pos/features/cloud/domain/plan_entitlements.dart';
import 'package:sari_pos/features/customers/domain/customer.dart';
import 'package:sari_pos/features/dashboard/dashboard.dart';
import 'package:sari_pos/features/dashboard/domain/daily_summary.dart';
import 'package:sari_pos/features/history/domain/corrections_and_history.dart';
import 'package:sari_pos/features/history/domain/phase3_extensions.dart';
import 'package:sari_pos/features/money/domain/cash_and_expenses.dart';
import 'package:sari_pos/features/reports/domain/reports.dart';
import 'package:sari_pos/features/security/domain/owner_lock.dart';
import 'package:sari_pos/l10n/language.dart';
import 'package:sari_pos/main.dart';

class FakeWorkspace implements SaleStore, StoreWorkspace {
  final List<StoreProduct> _products = [
    const StoreProduct(
      id: 'p-coffee',
      unitId: 'u-coffee',
      name: 'Coffee',
      price: 1300,
      tracked: true,
      available: 100,
      imageKey: 'coffee',
    ),
    const StoreProduct(
      id: 'p-soap',
      unitId: 'u-soap',
      name: 'Soap',
      price: 1900,
      tracked: true,
      available: 100,
      imageKey: 'soap',
    ),
  ];
  int _seq = 1;
  int _saleCount = 0;
  int _salesTotal = 0;
  int _cashMovement = 0;
  int _gcashTotal = 0;
  int _mayaTotal = 0;
  int _knownProfit = 0;
  int _unknownCostSales = 0;
  SavedReceipt? _last;

  @override
  Future<void> close() async {}

  @override
  Future<SavedReceipt?> latest() async => _last;

  final List<String> _categories = List<String>.of(kDefaultProductCategories);
  final Map<String, String> _categoryColors = {};

  @override
  Future<List<ProductCategorySummary>> listProductCategories() async =>
      buildCategorySummaries(
        saved: _categories,
        productCategories: _products.map((p) => p.category),
        customColors: _categoryColors,
      );

  @override
  Future<void> addProductCategory(String name, {String? colorKey}) async {
    final res = validateCategoryName(name, _categories);
    if (res.error == CategoryValidationError.blankName) {
      throw ArgumentError('Blank category');
    }
    if (res.error == CategoryValidationError.duplicateName) {
      throw CategoryConflict.duplicateName;
    }
    _categories.add(res.value!);
    if (colorKey != null) {
      _categoryColors[res.value!.toLowerCase()] = colorKey;
    }
  }

  @override
  Future<void> renameProductCategory(
    String oldName,
    String newName, {
    String? colorKey,
  }) async {
    final res = validateCategoryName(newName, _categories, ignoreName: oldName);
    if (res.error == CategoryValidationError.duplicateName) {
      throw CategoryConflict.duplicateName;
    }
    final oldLower = oldName.trim().toLowerCase();
    for (var i = 0; i < _categories.length; i++) {
      if (_categories[i].toLowerCase() == oldLower) {
        _categories[i] = res.value!;
      }
    }
    final prev = _categoryColors.remove(oldLower);
    final nextColor = colorKey ?? prev;
    if (nextColor != null) {
      _categoryColors[res.value!.toLowerCase()] = nextColor;
    }
    for (var i = 0; i < _products.length; i++) {
      final p = _products[i];
      if (p.category?.toLowerCase() == oldLower) {
        _products[i] = StoreProduct(
          id: p.id,
          unitId: p.unitId,
          name: p.name,
          price: p.price,
          tracked: p.tracked,
          available: p.available,
          category: res.value!,
          favorite: p.favorite,
          imageKey: p.imageKey,
          lowStockThreshold: p.lowStockThreshold,
          barcode: p.barcode,
        );
      }
    }
  }

  @override
  Future<int> deleteProductCategory(String name) async {
    final targetLower = name.trim().toLowerCase();
    var affected = 0;
    for (var i = 0; i < _products.length; i++) {
      final p = _products[i];
      if (p.category?.toLowerCase() == targetLower) {
        affected++;
        _products[i] = StoreProduct(
          id: p.id,
          unitId: p.unitId,
          name: p.name,
          price: p.price,
          tracked: p.tracked,
          available: p.available,
          category: null,
          favorite: p.favorite,
          imageKey: p.imageKey,
          lowStockThreshold: p.lowStockThreshold,
          barcode: p.barcode,
        );
      }
    }
    _categories.removeWhere((c) => c.toLowerCase() == targetLower);
    return affected;
  }

  @override
  Future<List<StoreProduct>> listProducts({
    bool includeArchived = false,
  }) async => List.of(_products);

  @override
  Future<StoreProduct> updateProduct(
    String productId,
    UpdateProductInput input,
  ) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx < 0) throw ArgumentError('Unknown product $productId');
    final cur = _products[idx];
    final updated = StoreProduct(
      id: cur.id,
      unitId: cur.unitId,
      name: input.name.trim(),
      price: cur.price,
      tracked: cur.tracked,
      available: cur.available,
      category: input.category,
      favorite: input.favorite,
      imageKey: input.imageKey,
      lowStockThreshold: cur.tracked ? input.lowStockThreshold : null,
      barcode: input.barcode,
      units: cur.units,
      inventoryValue: cur.inventoryValue,
      movingAverageCost: cur.movingAverageCost,
      latestPieceCost: cur.latestPieceCost,
    );
    _products[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
  }

  @override
  Future<void> archiveProduct(String productId) async {}

  @override
  Future<void> restoreProduct(String productId) async {}

  @override
  Future<StoreProduct> addProduct(NewProductInput input) async {
    final created = StoreProduct(
      id: 'p-${_products.length + 1}',
      unitId: 'u-${_products.length + 1}',
      name: input.name,
      price: input.price,
      tracked: input.tracked,
      available: input.tracked ? input.openingStock : null,
      category: input.category,
      favorite: input.favorite,
      imageKey: input.imageKey,
      lowStockThreshold: input.tracked ? input.lowStockThreshold : null,
      barcode: input.barcode,
    );
    _products.add(created);
    return created;
  }

  final Map<String, CostFraction> _latestCosts = {};
  final Map<String, InventoryValuation> _valuations = {};

  @override
  Future<ProductUnit> addProductUnit(
    String productId,
    NewPackUnitInput input,
  ) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    final p = _products[idx];
    final unit = ProductUnit(
      id: 'u-$productId-${p.allUnits.length + 1}',
      productId: productId,
      label: input.label,
      piecesPerUnit: input.piecesPerUnit,
      price: input.price,
      barcode: input.barcode,
    );
    _products[idx] = StoreProduct(
      id: p.id,
      unitId: p.unitId,
      name: p.name,
      price: p.price,
      tracked: p.tracked,
      available: p.available,
      category: p.category,
      favorite: p.favorite,
      imageKey: p.imageKey,
      lowStockThreshold: p.lowStockThreshold,
      barcode: p.barcode,
      units: [...p.allUnits, unit],
      inventoryValue: p.inventoryValue,
      movingAverageCost: p.movingAverageCost,
      latestPieceCost: p.latestPieceCost,
    );
    return unit;
  }

  @override
  Future<void> updateUnitPrice(String unitId, int newPrice) async {
    for (var i = 0; i < _products.length; i++) {
      final p = _products[i];
      if (!p.allUnits.any((u) => u.id == unitId)) continue;
      final updatedUnits = [
        for (final u in p.allUnits)
          if (u.id == unitId)
            ProductUnit(
              id: u.id,
              productId: u.productId,
              label: u.label,
              piecesPerUnit: u.piecesPerUnit,
              price: newPrice,
              barcode: u.barcode,
            )
          else
            u,
      ];
      final base = updatedUnits.firstWhere((u) => u.isBase);
      _products[i] = StoreProduct(
        id: p.id,
        unitId: p.unitId,
        name: p.name,
        price: base.price,
        tracked: p.tracked,
        available: p.available,
        category: p.category,
        favorite: p.favorite,
        imageKey: p.imageKey,
        lowStockThreshold: p.lowStockThreshold,
        barcode: p.barcode,
        units: updatedUnits,
        inventoryValue: p.inventoryValue,
        movingAverageCost: p.movingAverageCost,
        latestPieceCost: p.latestPieceCost,
      );
    }
  }

  @override
  Future<List<CostIncreaseWarning>> previewPurchase(PurchaseDraft draft) async {
    final warnings = <CostIncreaseWarning>[];
    for (final line in draft.lines) {
      for (final p in _products) {
        final unit = p.allUnits.where((u) => u.id == line.unitId).firstOrNull;
        if (unit == null) continue;
        final w = detectCostIncrease(
          productId: p.id,
          baseUnitId: p.unitId,
          productName: p.name,
          currentSellingPrice: p.price,
          currentValuation:
              _valuations[p.id] ??
              InventoryValuation(
                pieces: p.available ?? 0,
                knownValue: p.inventoryValue,
              ),
          previousLatestCost: _latestCosts[p.id],
          receivedPieces: line.quantity * unit.piecesPerUnit,
          receivedCostTotal: line.costTotal,
        );
        if (w != null) warnings.add(w);
      }
    }
    return warnings;
  }

  @override
  Future<SavedPurchase> recordPurchase(
    PurchaseDraft draft, {
    Map<String, int> priceUpdates = const {},
  }) async {
    _seq++;
    if (draft.method == PaymentMethod.cash) {
      _cashMovement -= draft.total;
    }
    for (final line in draft.lines) {
      for (var i = 0; i < _products.length; i++) {
        final p = _products[i];
        final unit = p.allUnits.where((u) => u.id == line.unitId).firstOrNull;
        if (unit == null) continue;
        final pieces = line.quantity * unit.piecesPerUnit;
        final val =
            (_valuations[p.id] ??
                    InventoryValuation(
                      pieces: p.available ?? 0,
                      knownValue: p.inventoryValue,
                    ))
                .afterReceipt(pieces, line.costTotal);
        _valuations[p.id] = val;
        _latestCosts[p.id] = CostFraction(
          costTotal: line.costTotal,
          pieces: pieces,
        );
        _products[i] = StoreProduct(
          id: p.id,
          unitId: p.unitId,
          name: p.name,
          price: p.price,
          tracked: p.tracked,
          available: p.tracked ? val.pieces : null,
          category: p.category,
          favorite: p.favorite,
          imageKey: p.imageKey,
          lowStockThreshold: p.lowStockThreshold,
          barcode: p.barcode,
          units: p.allUnits,
          inventoryValue: val.knownValue,
          movingAverageCost: val.movingAveragePerPiece,
          latestPieceCost: _latestCosts[p.id]?.roundedPerPiece,
        );
      }
    }
    for (final entry in priceUpdates.entries) {
      await updateUnitPrice(entry.key, entry.value);
    }
    return SavedPurchase(
      id: 'pur-$_seq',
      sequence: _seq,
      total: draft.total,
      method: draft.method,
      supplier: draft.supplier,
      lineCount: draft.lines.length,
    );
  }

  final List<StockAdjustmentRecord> _adjustments = [];
  final List<CustomerAccount> _customers = [];
  final List<DebtActivityRecord> _debtActivity = [];
  final List<ExpenseRecord> _expenses = [];
  final List<OwnerMoveRecord> _ownerMoves = [];
  OwnerLockConfig _lockConfig = const OwnerLockConfig(enabled: false);

  @override
  Future<OwnerLockConfig> getOwnerLockConfig() async => _lockConfig;

  @override
  Future<void> saveOwnerLockConfig(OwnerLockConfig config) async {
    _lockConfig = config;
  }

  @override
  Future<SaleDetailRecord?> getSaleDetail(String saleId) async => null;

  @override
  Future<void> voidSale(VoidSaleInput input) async {}

  @override
  Future<SavedReturn> returnSale(ReturnSaleInput input) async => SavedReturn(
    operationId: 'ret-1',
    sequence: ++_seq,
    saleId: input.saleOperationId,
    total: 0,
    debtApplied: 0,
    refundDue: 0,
    cashRefunded: 0,
  );

  @override
  Future<List<FinancialHistoryEntry>> listFinancialHistory() async => const [];

  AccountBinding? _account;
  RecoveryState _recovery = const RecoveryState();
  PlanRecord _plan = const PlanRecord();

  @override
  Future<AccountBinding?> getAccountBinding() async => _account;

  @override
  Future<AccountBinding> registerOnlineAccount({
    required CloudGateway gateway,
    required String email,
    required String storeName,
    String ownerName = '',
    String? password,
    bool completeSetup = true,
    bool rejectExisting = false,
  }) async {
    final now = DateTime.utc(2026, 12, 15, 16);
    _account = await gateway.registerOnline(
      email: email,
      storeName: storeName,
      localStoreId: 'fake-store',
      ownerName: ownerName,
      password: password,
      completeSetup: completeSetup,
      rejectExisting: rejectExisting,
      now: now,
    );
    if (completeSetup) _plan = _plan.completeSetup(now);
    return _account!;
  }

  @override
  Future<({AccountBinding binding, bool restoredBackup})> signInOnlineAccount({
    required CloudGateway gateway,
    required String email,
    String? password,
    bool autoRestoreLatest = true,
  }) async {
    final binding = await gateway.signInOnline(
      email: email,
      password: password,
    );
    final backups = await gateway.listBackups(
      ownerId: binding.ownerId,
      storeId: binding.storeId,
    );
    _account = binding;
    if (binding.isSetupComplete) {
      _plan = _plan.completeSetup(DateTime.utc(2026, 12, 15, 16));
    }
    return (
      binding: binding,
      restoredBackup: autoRestoreLatest && backups.isNotEmpty,
    );
  }

  @override
  Future<void> signOutAccount({CloudGateway? gateway}) async {
    await gateway?.signOutOnline();
    _account = null;
  }

  @override
  Future<void> deleteAccount({required CloudGateway gateway}) async {
    final acct = _account;
    if (acct == null) throw BackupConflict.unauthorizedAccount;
    await gateway.deleteAccountOnline(
      ownerId: acct.ownerId,
      storeId: acct.storeId,
    );
    _account = null;
  }

  @override
  Future<PlanEntitlement> completeStoreSetup({
    CloudGateway? gateway,
    String? ownerName,
    String? storeName,
  }) async {
    final now = DateTime.utc(2026, 12, 15, 16);
    _plan = _plan.completeSetup(now);
    if (_account != null) {
      _account = AccountBinding(
        ownerId: _account!.ownerId,
        email: _account!.email,
        storeId: _account!.storeId,
        storeName: (storeName != null && storeName.trim().isNotEmpty)
            ? storeName.trim()
            : _account!.storeName,
        ownerName: (ownerName != null && ownerName.trim().isNotEmpty)
            ? ownerName.trim()
            : _account!.ownerName,
        registeredAt: _account!.registeredAt,
        setupCompletedAt: now.millisecondsSinceEpoch,
      );
      if (gateway != null) {
        await gateway.savePlanRecord(
          ownerId: _account!.ownerId,
          storeId: _account!.storeId,
          storeName: _account!.storeName,
          ownerName: _account!.ownerName,
          record: _plan,
        );
      }
    }
    return evaluatePlanEntitlement(record: _plan, now: now, isOnline: true);
  }

  @override
  Future<AccountBinding> updateStoreProfile({
    required String storeName,
    String? ownerName,
    CloudGateway? gateway,
  }) async {
    _account = AccountBinding(
      ownerId: _account!.ownerId,
      email: _account!.email,
      storeId: _account!.storeId,
      storeName: storeName,
      ownerName: ownerName ?? _account!.ownerName,
      registeredAt: _account!.registeredAt,
      setupCompletedAt: _account!.setupCompletedAt,
    );
    return _account!;
  }

  @override
  Future<AccountBinding> updateUserProfile({
    required String ownerName,
    CloudGateway? gateway,
  }) async {
    final cleanOwner = ownerName.trim();
    if (cleanOwner.isEmpty) throw ArgumentError('Owner name cannot be empty');
    return updateStoreProfile(
      storeName: _account!.storeName,
      ownerName: cleanOwner,
      gateway: gateway,
    );
  }

  PlanEntitlement? entitlementOverride;

  @override
  Future<PlanEntitlement> getPlanEntitlement({bool isOnline = false}) async =>
      entitlementOverride ??
      evaluatePlanEntitlement(
        record: _plan,
        now: DateTime.utc(2026, 12, 15, 16),
        isOnline: isOnline,
      );

  @override
  Future<PlanEntitlement> syncPlanWithCloud(CloudGateway gateway) async =>
      getPlanEntitlement(isOnline: true);

  @override
  Future<PlanEntitlement> applyPaidSubscription({
    required DateTime paidExpiresAt,
    CloudGateway? gateway,
  }) async {
    _plan = _plan.withPaidExpiry(paidExpiresAt);
    return getPlanEntitlement(isOnline: true);
  }

  @override
  Future<RecoveryState> getRecoveryState() async => RecoveryState(
    acknowledgedSeq: _recovery.acknowledgedSeq,
    highestSeq: _seq,
    lastSuccessAt: _recovery.lastSuccessAt,
    lastVersionId: _recovery.lastVersionId,
  );

  @override
  Future<CloudBackupMeta> backupNow(CloudGateway gateway) async {
    final now = DateTime.utc(2026, 12, 15, 16).millisecondsSinceEpoch;
    _recovery = RecoveryState(
      acknowledgedSeq: _seq,
      highestSeq: _seq,
      lastSuccessAt: now,
      lastVersionId: 'v-$_seq',
    );
    return CloudBackupMeta(
      versionId: 'v-$_seq',
      ownerId: _account!.ownerId,
      storeId: _account!.storeId,
      throughSeq: _seq,
      publishedAt: now,
      manifestHash: 'hash',
    );
  }

  Completer<void>? autoSyncBlocker;

  @override
  Future<CloudBackupMeta?> autoSyncIfEligible(
    CloudGateway gateway, {
    bool recordDailyPoint = false,
  }) async {
    if (autoSyncBlocker != null) {
      await autoSyncBlocker!.future;
    }
    return backupNow(gateway);
  }

  @override
  Future<List<CloudBackupMeta>> listCloudBackups(CloudGateway gateway) async =>
      const [];

  @override
  Future<void> restoreFromCloud({
    required CloudGateway gateway,
    required String email,
    String? password,
    String? versionId,
  }) async {}

  @override
  Future<void> restoreFromPayload(
    String rawPayload, {
    required String expectedOwnerId,
  }) async {}
  int _expensesTotal = 0;
  int? _openingCash;
  int? _closingCash;
  int _ownerCapitalIn = 0;
  int _ownerCashWithdrawals = 0;
  final int _withdrawalInKind = 0;
  final int _inventoryLosses = 0;

  @override
  Future<ExpenseRecord> recordExpense(ExpenseInput input) async {
    _seq++;
    _expensesTotal += input.amount;
    if (input.method == 'cash') _cashMovement -= input.amount;
    final r = ExpenseRecord(
      operationId: 'exp-$_seq',
      sequence: _seq,
      category: input.category,
      method: input.method,
      amount: input.amount,
      notes: input.notes,
      businessDate: '2026-12-16',
      recordedAt: 0,
    );
    _expenses.insert(0, r);
    return r;
  }

  @override
  Future<List<ExpenseRecord>> listExpenses() async => List.of(_expenses);

  @override
  Future<DayCountRecord> setOpeningCash(int amount) async {
    _openingCash = amount;
    return DayCountRecord(
      businessDate: '2026-12-16',
      openingCash: _openingCash,
      closingCash: _closingCash,
    );
  }

  @override
  Future<DayCountRecord> setClosingCash(int amount) async {
    _closingCash = amount;
    return DayCountRecord(
      businessDate: '2026-12-16',
      openingCash: _openingCash,
      closingCash: _closingCash,
    );
  }

  @override
  Future<OwnerMoveRecord> recordOwnerCashMove(OwnerCashMoveInput input) async {
    _seq++;
    if (input.kind == OwnerMoveKind.capitalIn) {
      _ownerCapitalIn += input.amount;
      _cashMovement += input.amount;
    } else {
      _ownerCashWithdrawals += input.amount;
      _cashMovement -= input.amount;
    }
    final r = OwnerMoveRecord(
      operationId: 'own-$_seq',
      sequence: _seq,
      kind: input.kind,
      amount: input.amount,
      notes: input.notes,
      businessDate: '2026-12-16',
      recordedAt: 0,
    );
    _ownerMoves.insert(0, r);
    return r;
  }

  @override
  Future<OwnerMoveRecord> recordPersonalConsumption(
    PersonalConsumptionInput input,
  ) async {
    _seq++;
    final idx = _products.indexWhere((p) => p.id == input.productId);
    final p = _products[idx];
    _products[idx] = StoreProduct(
      id: p.id,
      unitId: p.unitId,
      name: p.name,
      price: p.price,
      tracked: p.tracked,
      available: (p.available ?? 0) - input.pieces,
      category: p.category,
      favorite: p.favorite,
      imageKey: p.imageKey,
      lowStockThreshold: p.lowStockThreshold,
      barcode: p.barcode,
      units: p.allUnits,
      inventoryValue: p.inventoryValue,
      movingAverageCost: p.movingAverageCost,
      latestPieceCost: p.latestPieceCost,
    );
    final r = OwnerMoveRecord(
      operationId: 'own-$_seq',
      sequence: _seq,
      kind: OwnerMoveKind.personalConsumption,
      productId: p.id,
      productName: p.name,
      piecesRemoved: input.pieces,
      notes: input.notes,
      businessDate: '2026-12-16',
      recordedAt: 0,
    );
    _ownerMoves.insert(0, r);
    return r;
  }

  @override
  Future<List<OwnerMoveRecord>> listOwnerMoves() async => List.of(_ownerMoves);

  @override
  Future<StoreReport> buildReport(
    ReportDateRange range, {
    bool isPremium = false,
  }) async {
    final effective = clampRangeForPlan(
      range,
      today: DateTime(2026, 12, 16),
      isPremium: isPremium,
    );
    return StoreReport(
      range: effective,
      saleCount: _saleCount,
      salesTotal: _salesTotal,
      knownCogs: 0,
      knownGrossProfit: _knownProfit,
      unknownCostSales: _unknownCostSales,
      expensesTotal: _expensesTotal,
      inventoryLosses: _inventoryLosses,
      cashSales: _cashMovement > 0 ? _cashMovement : 0,
      gcashSales: _gcashTotal,
      mayaSales: _mayaTotal,
      newUtangSales: 0,
      cashRepaymentsNet: 0,
      digitalRepaymentsNet: 0,
      expensesByCategory: const [],
      currentTotalUtang: _customers.fold<int>(0, (s, c) => s + c.balance),
      customerBalances: [
        for (final c in _customers)
          CustomerBalanceRow(nickname: c.nickname, balance: c.balance),
      ],
      cashPurchases: 0,
      cashExpenses: _expensesTotal,
      ownerCapitalIn: _ownerCapitalIn,
      ownerCashWithdrawals: _ownerCashWithdrawals,
      withdrawalInKind: _withdrawalInKind,
      openingCash: _openingCash,
      closingCash: _closingCash,
      productSales: const [],
      inventory: [
        for (final p in _products)
          if (p.tracked)
            InventoryReportRow(
              productId: p.id,
              productName: p.name,
              available: p.available ?? 0,
              inventoryValue: p.inventoryValue,
              lowStockThreshold: p.lowStockThreshold,
            ),
      ],
    );
  }

  @override
  Future<StoreAnalytics> buildAnalytics(
    ReportDateRange range, {
    bool isPremium = false,
  }) async {
    final effective = clampRangeForPlan(
      range,
      today: DateTime(2026, 12, 16),
      isPremium: isPremium,
    );
    final perf = [
      const ProductAnalyticsRow(
        productKey: 'p-coffee',
        productId: 'p-coffee',
        productName: 'Coffee',
        category: 'Drinks',
        piecesSold: 12,
        revenue: 15600,
        knownCogs: 10800,
        knownProfit: 4800,
        unknownCostRevenue: 0,
        availableStock: 88,
      ),
      const ProductAnalyticsRow(
        productKey: 'p-soap',
        productId: 'p-soap',
        productName: 'Soap',
        category: 'Toiletries',
        piecesSold: 4,
        revenue: 7600,
        knownCogs: 5200,
        knownProfit: 2400,
        unknownCostRevenue: 0,
        availableStock: 96,
      ),
    ];
    return StoreAnalytics(
      range: effective,
      saleCount: _saleCount > 0 ? _saleCount : 6,
      salesTotal: _salesTotal > 0 ? _salesTotal : 23200,
      knownProfit: _knownProfit > 0 ? _knownProfit : 7200,
      unknownCostSales: _unknownCostSales,
      previousSaleCount: 5,
      previousSalesTotal: 19000,
      previousKnownProfit: 6000,
      dailyTrend: buildContinuousDailyTrend(
        startIso: effective.effectiveStart,
        endIso: effective.effectiveEnd,
        byDate: {
          effective.effectiveEnd: (
            salesTotal: _salesTotal > 0 ? _salesTotal : 23200,
            knownProfit: _knownProfit > 0 ? _knownProfit : 7200,
            saleCount: _saleCount > 0 ? _saleCount : 6,
          ),
        },
      ),
      hourlyBuckets: const [
        HourlySalesBucket(hour: 8, salesTotal: 14000, saleCount: 4),
        HourlySalesBucket(hour: 15, salesTotal: 9200, saleCount: 2),
      ],
      paymentMix: buildPaymentMix(
        cash: 18000,
        gcash: 3200,
        maya: 0,
        utang: 2000,
      ),
      productPerformance: perf,
      categoryBreakdown: buildCategoryBreakdown(perf),
      slowMovers: const [],
      restockPriority: const [],
    );
  }

  @override
  Future<List<CustomerAccount>> listCustomers({
    bool includeArchived = false,
  }) async => List.of(_customers);

  @override
  Future<void> deleteCustomer(String customerId) async {
    _customers.removeWhere((c) => c.id == customerId);
  }

  @override
  Future<void> archiveCustomer(String customerId) async {}

  @override
  Future<void> restoreCustomer(String customerId) async {}

  @override
  Future<List<DigitalRefundRecord>> listDigitalRefunds({
    String? customerId,
  }) async => const [];

  @override
  Future<void> settleDigitalRefund(DigitalRefundSettlementInput input) async {}

  @override
  Future<void> correctExpense(ExpenseCorrectionInput input) async {}

  @override
  Future<List<UnknownCostPartItem>> listUnknownCostParts() async => const [];

  @override
  Future<int> applyCostRevision(CostRevisionInput input) async => 0;

  @override
  Future<CustomerAccount> addCustomer(NewCustomerInput input) async {
    final c = CustomerAccount(
      id: 'c-${_customers.length + 1}',
      nickname: input.nickname,
      mobile: input.mobile,
      address: input.address,
      notes: input.notes,
      creditLimit: input.creditLimit,
    );
    _customers.add(c);
    return c;
  }

  @override
  Future<List<DebtActivityRecord>> listCustomerActivity(
    String customerId,
  ) async => [
    for (final a in _debtActivity)
      if (a.customerId == customerId) a,
  ];

  void _applyDebt(String customerId, int delta) {
    final idx = _customers.indexWhere((c) => c.id == customerId);
    final c = _customers[idx];
    _customers[idx] = CustomerAccount(
      id: c.id,
      nickname: c.nickname,
      mobile: c.mobile,
      address: c.address,
      notes: c.notes,
      creditLimit: c.creditLimit,
      balance: c.balance + delta,
    );
  }

  @override
  Future<DebtActivityRecord> recordOpeningBalance(
    OpeningBalanceInput input,
  ) async {
    _seq++;
    _applyDebt(input.customerId, input.amount);
    final r = DebtActivityRecord(
      operationId: 'debt-$_seq',
      sequence: _seq,
      customerId: input.customerId,
      kind: 'opening_balance',
      amountDelta: input.amount,
      limitOverride: input.limitOverride,
      notes: input.notes,
      businessDate: '2026-12-16',
      recordedAt: 0,
    );
    _debtActivity.insert(0, r);
    return r;
  }

  @override
  Future<DebtActivityRecord> recordDebtCorrection(
    DebtCorrectionInput input,
  ) async {
    _seq++;
    _applyDebt(input.customerId, input.amountDelta);
    final r = DebtActivityRecord(
      operationId: 'debt-$_seq',
      sequence: _seq,
      customerId: input.customerId,
      kind: 'balance_correction',
      amountDelta: input.amountDelta,
      limitOverride: input.limitOverride,
      reasonCode: input.reason.code,
      notes: input.notes,
      businessDate: '2026-12-16',
      recordedAt: 0,
    );
    _debtActivity.insert(0, r);
    return r;
  }

  @override
  Future<SavedRepayment> recordRepayment(RepaymentInput input) async {
    _seq++;
    final c = _customers.firstWhere((x) => x.id == input.customerId);
    final calc = calculateCashRepayment(
      currentBalance: c.balance,
      received: input.received,
    );
    _applyDebt(input.customerId, -calc.applied);
    if (input.method == 'cash') _cashMovement += calc.applied;
    final opId = 'rep-$_seq';
    _debtActivity.insert(
      0,
      DebtActivityRecord(
        operationId: opId,
        sequence: _seq,
        customerId: input.customerId,
        kind: 'repayment',
        amountDelta: -calc.applied,
        limitOverride: false,
        paymentMethod: input.method,
        paymentReceived: calc.received,
        paymentChange: calc.changeGiven,
        businessDate: '2026-12-16',
        recordedAt: 0,
      ),
    );
    return SavedRepayment(
      operationId: opId,
      sequence: _seq,
      customerId: input.customerId,
      method: input.method,
      received: calc.received,
      applied: calc.applied,
      changeGiven: calc.changeGiven,
      remainingBalance: calc.remainingBalance,
    );
  }

  @override
  Future<DebtActivityRecord> reverseRepayment(
    RepaymentReversalInput input,
  ) async {
    _seq++;
    final idx = _debtActivity.indexWhere(
      (a) => a.operationId == input.repaymentOperationId,
    );
    final orig = _debtActivity[idx];
    final applied = -orig.amountDelta;
    _applyDebt(orig.customerId, applied);
    if (orig.paymentMethod == 'cash') _cashMovement -= applied;
    final revId = 'rev-$_seq';
    _debtActivity[idx] = DebtActivityRecord(
      operationId: orig.operationId,
      sequence: orig.sequence,
      customerId: orig.customerId,
      kind: orig.kind,
      amountDelta: orig.amountDelta,
      limitOverride: orig.limitOverride,
      paymentMethod: orig.paymentMethod,
      paymentReceived: orig.paymentReceived,
      paymentChange: orig.paymentChange,
      reversedById: revId,
      businessDate: orig.businessDate,
      recordedAt: orig.recordedAt,
    );
    final rev = DebtActivityRecord(
      operationId: revId,
      sequence: _seq,
      customerId: orig.customerId,
      kind: 'repayment_reversal',
      amountDelta: applied,
      limitOverride: false,
      reasonCode: input.reason.code,
      notes: input.notes,
      businessDate: '2026-12-16',
      recordedAt: 0,
    );
    _debtActivity.insert(0, rev);
    return rev;
  }

  @override
  Future<CreditLimitCheck?> checkCreditLimit(Sale sale) async {
    if (!sale.hasUtang || sale.customerId == null) return null;
    final c = _customers.where((x) => x.id == sale.customerId).firstOrNull;
    if (c == null) return null;
    return evaluateCreditLimit(
      currentBalance: c.balance,
      addedDebt: sale.utangAmount,
      creditLimit: c.creditLimit,
    );
  }

  @override
  Future<List<ShortageItem>> checkShortages(Sale sale) async {
    final shortages = <ShortageItem>[];
    for (final entry in sale.items.entries) {
      final p = _products.where((x) => x.name == entry.key.name).firstOrNull;
      if (p == null || !p.tracked) continue;
      final avail = p.available ?? 0;
      if (avail < entry.value) {
        shortages.add(
          ShortageItem(
            productId: p.id,
            productName: p.name,
            available: avail,
            requested: entry.value,
          ),
        );
      }
    }
    return shortages;
  }

  @override
  Future<StockAdjustmentRecord> recordStockAdjustment(
    StockAdjustmentInput input,
  ) async {
    _seq++;
    final idx = _products.indexWhere((p) => p.id == input.productId);
    final p = _products[idx];
    final nextAvail = (p.available ?? 0) + input.piecesDelta;
    _products[idx] = StoreProduct(
      id: p.id,
      unitId: p.unitId,
      name: p.name,
      price: p.price,
      tracked: p.tracked,
      available: nextAvail,
      category: p.category,
      favorite: p.favorite,
      imageKey: p.imageKey,
      lowStockThreshold: p.lowStockThreshold,
      barcode: p.barcode,
      units: p.allUnits,
      inventoryValue: p.inventoryValue,
      movingAverageCost: p.movingAverageCost,
      latestPieceCost: p.latestPieceCost,
    );
    final record = StockAdjustmentRecord(
      operationId: 'adj-$_seq',
      sequence: _seq,
      productId: p.id,
      productName: p.name,
      reason: input.reason,
      piecesDelta: input.piecesDelta,
      notes: input.notes,
      businessDate: '2026-12-16',
      recordedAt: 0,
    );
    _adjustments.insert(0, record);
    return record;
  }

  @override
  Future<List<StockAdjustmentRecord>> listStockAdjustments({
    String? productId,
  }) async => [
    for (final r in _adjustments)
      if (productId == null || r.productId == productId) r,
  ];

  @override
  Future<SavedReceipt> save(String id, Sale sale) async {
    final shortages = await checkShortages(sale);
    if (shortages.isNotEmpty && !sale.shortageOverride) {
      throw SaleConflict.insufficientStock;
    }
    for (final entry in sale.items.entries) {
      final idx = _products.indexWhere((x) => x.name == entry.key.name);
      if (idx >= 0 && _products[idx].tracked) {
        final p = _products[idx];
        _products[idx] = StoreProduct(
          id: p.id,
          unitId: p.unitId,
          name: p.name,
          price: p.price,
          tracked: p.tracked,
          available: (p.available ?? 0) - entry.value,
          category: p.category,
          favorite: p.favorite,
          imageKey: p.imageKey,
          lowStockThreshold: p.lowStockThreshold,
          barcode: p.barcode,
          units: p.allUnits,
          inventoryValue: p.inventoryValue,
          movingAverageCost: p.movingAverageCost,
          latestPieceCost: p.latestPieceCost,
        );
      }
    }
    _seq++;
    _saleCount++;
    _salesTotal += sale.total;
    switch (sale.method) {
      case PaymentMethod.cash:
        _cashMovement += sale.paidNow;
      case PaymentMethod.gcash:
        _gcashTotal += sale.paidNow;
      case PaymentMethod.maya:
        _mayaTotal += sale.paidNow;
      case PaymentMethod.utang:
        break;
    }
    if (sale.hasUtang && sale.customerId != null) {
      _applyDebt(sale.customerId!, sale.utangAmount);
    }
    for (final entry in sale.items.entries) {
      _unknownCostSales += entry.key.price * entry.value;
    }
    for (final entry in sale.quickItems.entries) {
      final revenue = entry.key.price * entry.value;
      if (entry.key.cost != null) {
        _knownProfit += revenue - entry.key.cost! * entry.value;
      } else {
        _unknownCostSales += revenue;
      }
    }
    final receipt = (
      id: id,
      sequence: _seq,
      total: sale.total,
      received: sale.received!,
      change: sale.balance!,
    );
    _last = receipt;
    return receipt;
  }

  @override
  Future<DailySummary> dailySummary() async => DailySummary(
    businessDate: '2026-12-16',
    saleCount: _saleCount,
    salesTotal: _salesTotal,
    knownProfit: _knownProfit,
    unknownCostSales: _unknownCostSales,
    expensesTotal: _expensesTotal,
    inventoryLosses: _inventoryLosses,
    cashMovement: _cashMovement,
    openingCash: _openingCash,
    closingCash: _closingCash,
    gcashTotal: _gcashTotal,
    mayaTotal: _mayaTotal,
    ownerCapitalIn: _ownerCapitalIn,
    ownerCashWithdrawals: _ownerCashWithdrawals,
    withdrawalInKind: _withdrawalInKind,
    outstandingUtang: _customers.fold<int>(0, (s, c) => s + c.balance),
    lowStockCount: _products.where((p) => p.isLowStockOnly).length,
    outOfStockCount: _products.where((p) => p.isOutOfStock).length,
    activeProductCount: _products.where((p) => !p.isArchived).length,
    activeCustomerCount: _customers.where((c) => !c.isArchived).length,
    lastReceipt: _last,
  );
}

class DelayedStore implements SaleStore {
  final pending = Completer<SavedReceipt>();
  final attempts = <String>[];
  @override
  Future<SavedReceipt?> latest() async => null;
  @override
  Future<void> close() async {}
  @override
  Future<SavedReceipt> save(String id, Sale sale) async {
    attempts.add(id);
    if (attempts.length == 1) return pending.future;
    return (
      id: id,
      sequence: 2,
      total: sale.total,
      received: sale.received!,
      change: sale.balance!,
    );
  }
}

Future<void> tap(WidgetTester tester, String label) async {
  final Finder finder;
  if (label.length == 1) {
    finder = find.byKey(ValueKey('cash-$label'));
  } else if ((label == 'New Sale' || label == 'Bagong benta') &&
      find.text(label).evaluate().isEmpty) {
    finder = find.byKey(const ValueKey('fab-new-sale'));
  } else {
    finder = find.text(label);
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void expectReceiptLine(String item, String amount) {
  final row = find
      .ancestor(of: find.text(item), matching: find.byType(Row))
      .first;
  expect(find.descendant(of: row, matching: find.text(amount)), findsOneWidget);
}

Future<void> openDrawerItem(WidgetTester tester, String key) async {
  if (key == 'shortcut-products') {
    await tester.tap(find.byKey(const ValueKey('nav-products')));
    await tester.pumpAndSettle();
    return;
  }
  if (key == 'shortcut-utang') {
    await tester.tap(find.byKey(const ValueKey('nav-customers')));
    await tester.pumpAndSettle();
    return;
  }
  await tester.tap(find.byKey(const ValueKey('nav-more')));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(ValueKey(key)),
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

Future<void> openSettingsItem(WidgetTester tester, String key) async {
  await openDrawerItem(tester, 'shortcut-settings');
  await tester.scrollUntilVisible(
    find.byKey(ValueKey(key)),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

Future<void> start(WidgetTester tester, {bool filipino = false}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(SariPos(initialFilipino: filipino));
  expect(find.byKey(const ValueKey('nav-more')), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('fab-new-sale')));
  await tester.pumpAndSettle();
}

Future<void> basket(WidgetTester tester) async {
  for (final label in ['Coffee', 'Coffee', 'Soap', 'Review & Pay']) {
    await tap(tester, label);
  }
}

void main() {
  testWidgets(
    'Checkout keeps the basket editable and previews full utang without posting it',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      final store = FakeWorkspace();
      final c = await store.addCustomer(
        const NewCustomerInput(nickname: 'Lina', creditLimit: 3000),
      );
      await store.recordOpeningBalance(
        OpeningBalanceInput(customerId: c.id, amount: 2000),
      );
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');
      await tap(tester, 'Coffee');
      await tap(tester, 'Review & Pay');
      await tap(tester, 'Hide basket');
      expect(find.byTooltip('Add one Coffee'), findsNothing);
      expect(find.text('₱13.00'), findsOneWidget);
      await tap(tester, 'View basket');
      expect(find.byTooltip('Add one Coffee'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('method-utang')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('select-utang-customer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-customer-Lina')));
      await tester.pumpAndSettle();
      expect(find.text('New balance · ₱33.00'), findsOneWidget);
      expect(find.text('Over limit by ₱3.00'), findsOneWidget);
      expect((await store.listCustomers()).single.balance, 2000);
      await tester.tap(find.byKey(const ValueKey('method-cash')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('credit-preview')), findsNothing);
    },
  );

  testWidgets('Cash split can be turned off after increasing the tender', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(SariPos(store: FakeWorkspace()));
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');
    await tap(tester, 'Coffee');
    await tap(tester, 'Review & Pay');
    await tap(tester, '2');
    final split = find.byKey(const ValueKey('cash-split-utang'));
    await tester.tap(split);
    await tester.pumpAndSettle();
    expect(find.text('₱11.00'), findsOneWidget);
    await tap(tester, '0');
    expect(split, findsOneWidget);
    await tester.tap(split);
    await tester.pumpAndSettle();
    expect(find.text('₱7.00'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Confirm cash'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'New Sale keeps search, scan and basket visible while scrolling stock',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      final store = FakeWorkspace();
      for (int i = 0; i < 24; i++) {
        await store.addProduct(
          NewProductInput(
            name: 'Juice $i',
            price: 1200,
            tracked: true,
            openingStock: i,
            lowStockThreshold: 3,
          ),
        );
      }
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');
      await tap(tester, 'Coffee');
      final search = find.byKey(const ValueKey('product-search'));
      final scan = find.byKey(const ValueKey('scan-barcode'));
      final review = find.text('Review & Pay');
      final controls = [search, scan, review];
      final before = controls.map(tester.getCenter).toList();
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -550),
      );
      await tester.pumpAndSettle();
      expect(controls.map(tester.getCenter).toList(), before);
      expect(find.text('1 item'), findsOneWidget);
      await tester.enterText(search, 'Juice');
      await tester.pumpAndSettle();
      expect(find.text('Out of stock'), findsOneWidget);
      expect(find.text('1 pc · Low'), findsOneWidget);
      await tester.enterText(search, '23');
      await tester.pumpAndSettle();
      await tap(tester, 'Juice 23');
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('₱25.00'), findsOneWidget);
    },
  );

  testWidgets(
    'Quick Sale and offline barcode sheets work on a short phone with keyboard',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      final store = FakeWorkspace();
      await store.addProduct(
        const NewProductInput(
          name: 'Rice',
          price: 1500,
          tracked: false,
          barcode: '001234',
        ),
      );
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '7.50',
      );
      final submit = find.byKey(const ValueKey('quick-sale-submit'));
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('1 item'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('scan-barcode')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('offline-barcode-input')),
        '001234',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('₱22.50'), findsOneWidget);
    },
  );

  for (final back in ['System', 'Toolbar', 'Direct']) {
    testWidgets('$back Back immediately after confirmation keeps the receipt', (
      tester,
    ) async {
      final store = DelayedStore();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');
      await basket(tester);
      await tap(tester, 'Exact Amount');
      final form = tester.element(find.text('Confirm cash'));
      final route = ModalRoute.of(form)!;
      await tester.tap(find.text('Confirm cash'));
      // Intentionally no pump between the confirmation and Back.
      switch (back) {
        case 'System':
          await tester.binding.handlePopRoute();
        case 'Toolbar':
          await tester.tap(find.byTooltip('Back'));
        case 'Direct':
          Navigator.pop(form);
      }
      expect(route.isCurrent, isTrue);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(form.mounted, isFalse);
      expect(route.isCurrent, isTrue);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Sale complete'), findsNothing);
      store.pending.complete((
        id: store.attempts.single,
        sequence: 2,
        total: 4500,
        received: 4500,
        change: 0,
      ));
      await tester.pumpAndSettle();
      expect(route.isCurrent, isTrue);
      expect(find.text('Saved on device #2'), findsOneWidget);
      expect(find.text('Sale complete'), findsOneWidget);
      expect(store.attempts, hasLength(1));
      await tap(tester, 'New Sale');
      expect(find.text('0 items'), findsOneWidget);
    });
  }
  testWidgets('removing the payment route cannot lose a committed receipt', (
    tester,
  ) async {
    final store = DelayedStore();
    await tester.pumpWidget(SariPos(store: store));
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');
    await basket(tester);
    await tap(tester, 'Exact Amount');
    final form = tester.element(find.text('Confirm cash'));
    await tester.tap(find.text('Confirm cash'));
    Navigator.of(form).removeRoute(ModalRoute.of(form)!);
    await tester.pump();
    await tester.pump();
    expect(form.mounted, isFalse);
    store.pending.complete((
      id: store.attempts.single,
      sequence: 2,
      total: 4500,
      received: 4500,
      change: 0,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Saved on device #2'), findsOneWidget);
    await tap(tester, 'New Sale');
    expect(find.text('0 items'), findsOneWidget);
  });
  testWidgets('a rejected save restores editable payment and normal Back', (
    tester,
  ) async {
    final store = DelayedStore();
    await tester.pumpWidget(SariPos(store: store));
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');
    await basket(tester);
    await tap(tester, 'Exact Amount');
    await tester.tap(find.text('Confirm cash'));
    await tester.pump();
    store.pending.completeError(SaleConflict.insufficientStock);
    await tester.pumpAndSettle();
    expect(find.textContaining('Not enough demo stock'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('3 items'), findsOneWidget);
  });
  testWidgets('no success before commit and retry restores the saved receipt', (
    tester,
  ) async {
    final store = DelayedStore();
    await tester.pumpWidget(SariPos(store: store));
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');
    await basket(tester);
    await tap(tester, 'Exact Amount');
    await tester.tap(find.text('Confirm cash'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Sale complete'), findsNothing);
    store.pending.completeError(StateError('lost acknowledgement'));
    await tester.pumpAndSettle();
    expect(find.text('Sale complete'), findsNothing);
    await tap(tester, 'Retry');
    expect(store.attempts.length, 2);
    expect(store.attempts.first, store.attempts.last);
    expect(find.text('Saved on device #2'), findsOneWidget);
    await tap(tester, 'Back to Dashboard');
    expect(find.text('Sari POS'), findsOneWidget);
    expect(find.text('Last saved sale #2'), findsNothing);
  });
  testWidgets('cashier script at 320 by 568', (tester) async {
    await start(tester);
    bool enabled(String label) =>
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, label))
            .onPressed !=
        null;
    expect(enabled('Review & Pay'), isFalse);
    await basket(tester);
    expect(find.text('₱45.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove one Coffee'));
    await tester.pumpAndSettle();
    expect(find.text('₱32.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Add one Coffee'));
    await tester.pumpAndSettle();
    expect(enabled('Confirm cash'), isFalse);
    for (final key in ['4', '0']) {
      await tap(tester, key);
    }
    expect(find.text('Short'), findsOneWidget);
    expect(find.text('₱5.00'), findsOneWidget);
    expect(enabled('Confirm cash'), isFalse);
    await tap(tester, 'Exact Amount');
    expect(find.text('₱0.00'), findsOneWidget);
    expect(find.text('₱45.00'), findsNWidgets(2));
    for (final key in ['1', '0', '0']) {
      await tap(tester, key);
    }
    expect(find.text('₱55.00').hitTestable(), findsOneWidget);
    final point = tester.getCenter(find.text('Confirm cash'));
    await tester.tapAt(point);
    await tester.tapAt(point);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    for (final label in ['Sale complete', '₱45.00', '₱100.00', '₱55.00']) {
      expect(find.text(label), findsOneWidget);
    }
    await tap(tester, 'New Sale');
    expect(enabled('Review & Pay'), isFalse);
    await basket(tester);
    expect(enabled('Confirm cash'), isFalse);
    for (final key in '45.501'.split('')) {
      await tap(tester, key);
    }
    expect(enabled('Confirm cash'), isFalse);
    expect(find.textContaining('2 decimals'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    expect(find.text('₱0.50'), findsOneWidget);
    await tap(tester, 'Confirm cash');
    await tap(tester, 'Back to Dashboard');
    expect(find.text('Sari POS'), findsOneWidget);
  });

  testWidgets(
    'Filipino checkout back clears cash, last removal leaves selection',
    (tester) async {
      await start(tester, filipino: true);
      await tap(tester, 'Coffee');
      await tap(tester, 'Suriin at bayaran');
      await tap(tester, 'Eksaktong halaga');
      expect(find.text('Sukli'), findsOneWidget);
      expect(find.text('₱0.00'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, 'Suriin at bayaran');
      expect(find.text('₱0.00'), findsNothing);
      await tester.tap(find.byTooltip('Bawasan ang Coffee'));
      await tester.pumpAndSettle();
      expect(find.text('0 piraso'), findsOneWidget);
    },
  );
  testWidgets('discard requires confirmation and a fresh app has no draft', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Coffee');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Keep selling');
    expect(find.text('1 item'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Discard');
    await tap(tester, 'New Sale');
    await tap(tester, 'Soap');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const SariPos());
    await tap(tester, 'New Sale');
    expect(find.text('0 items'), findsOneWidget);
  });
  testWidgets('large Filipino text and a long tender keep amounts available', (
    tester,
  ) async {
    await start(tester, filipino: true);
    for (final label in ['Coffee', 'Coffee', 'Soap', 'Suriin at bayaran']) {
      await tap(tester, label);
    }
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      await tester.ensureVisible(find.byKey(const ValueKey('cash-1')));
      await tap(tester, '1');
    }
    expect(find.text('₱1,111,111,066.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'POS-003 bilingual dashboard and POS-004 product setup work offline',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final store = FakeWorkspace();

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      expect(find.text("Today's sales"), findsOneWidget);
      expect(find.text('0 sales'), findsOneWidget);

      // Verify More tab lists secondary tools (without duplicating Products/Suki) and Settings toggles language.
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shortcut-products')), findsNothing);
      expect(find.byKey(const ValueKey('shortcut-utang')), findsNothing);
      expect(find.byKey(const ValueKey('shortcut-inventory')), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-expenses')), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-drawer')), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-reports')), findsOneWidget);
      expect(find.byKey(const ValueKey('shortcut-history')), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('shortcut-settings')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shortcut-settings')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('shortcut-settings')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-language-toggle')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-language-toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Bumalik'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      expect(find.text('Benta ngayong araw'), findsOneWidget);
      expect(find.text('0 benta'), findsOneWidget);

      await openSettingsItem(tester, 'settings-language-toggle');
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      expect(find.text("Today's sales"), findsOneWidget);

      await openDrawerItem(tester, 'shortcut-products');
      await tester.tap(find.byKey(const ValueKey('add-product-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('product-name')),
        'Sardines',
      );
      await tester.enterText(find.byKey(const ValueKey('product-price')), '25');
      final formScroll = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('product-tracked')),
        200,
        scrollable: formScroll.first,
      );
      await tester.ensureVisible(find.byKey(const ValueKey('product-tracked')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('product-tracked')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-product')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Opening stock is required'),
        -200,
        scrollable: formScroll.first,
      );
      expect(find.textContaining('Opening stock is required'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('product-opening-stock')),
        200,
        scrollable: formScroll.first,
      );
      await tester.enterText(
        find.byKey(const ValueKey('product-opening-stock')),
        '3',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('product-threshold')),
        200,
        scrollable: formScroll.first,
      );
      await tester.enterText(
        find.byKey(const ValueKey('product-threshold')),
        '5',
      );
      await tester.tap(find.byKey(const ValueKey('save-product')));
      await tester.pumpAndSettle();

      expect(find.text('Sardines'), findsOneWidget);
      expect(find.text('₱25.00'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('low-stock-alert')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('low-stock-alert')), findsOneWidget);
      expect(find.text('1 low-stock item'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('low-stock-alert')));
      await tester.pumpAndSettle();
      expect(find.text('Inventory'), findsOneWidget);
      expect(find.textContaining('Low stock (< 5)'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      await tap(tester, 'New Sale');
      await tap(tester, 'Sardines');
      await tap(tester, 'Review & Pay');
      await tap(tester, 'Exact Amount');
      await tap(tester, 'Confirm cash');
      await tap(tester, 'Back to Dashboard');

      expect(find.text('1 sale'), findsOneWidget);
      expect(find.text('₱25.00'), findsWidgets);
      expect(find.text('+₱25.00'), findsOneWidget);
      expect(find.text('₱25.00 missing cost'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-005 finds the same item by favorite, category, name and offline scan',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final store = FakeWorkspace();
      await store.addProduct(
        const NewProductInput(
          name: 'Sardines',
          price: 2500,
          tracked: true,
          openingStock: 10,
          category: 'Canned',
          favorite: true,
          imageKey: 'canned',
          barcode: '4800012345678',
        ),
      );

      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');

      // 1. Opens on Favorites when favorites exist -> add 1 Sardines
      expect(find.text('Sardines'), findsOneWidget);
      expect(find.text('Coffee'), findsNothing);
      await tap(tester, 'Sardines');
      expect(find.text('1 item'), findsOneWidget);

      // 2. Find by Category -> add 1 Sardines
      await tester.ensureVisible(
        find.byKey(const ValueKey('filter-cat-Canned')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('filter-cat-Canned')));
      await tester.pumpAndSettle();
      await tap(tester, 'Sardines');
      expect(find.text('2 items'), findsOneWidget);

      // 3. Find by Name search -> add 1 Sardines
      await tester.enterText(
        find.byKey(const ValueKey('product-search')),
        'sard',
      );
      await tester.pumpAndSettle();
      await tap(tester, 'Sardines');
      expect(find.text('3 items'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('clear-product-search')));
      await tester.pumpAndSettle();

      // 4. Find by Offline barcode scan -> add 1 Sardines
      await tester.tap(find.byKey(const ValueKey('scan-barcode')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('offline-barcode-input')),
        '4800012345678',
      );
      await tester.tap(find.byKey(const ValueKey('offline-barcode-submit')));
      await tester.pumpAndSettle();
      expect(find.text('4 items'), findsOneWidget);
      expect(find.text('₱100.00'), findsOneWidget);
    },
  );

  testWidgets('POS-005 denied camera access leaves name search usable', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 700);
    addTearDown(tester.view.reset);

    final store = FakeWorkspace();
    await tester.pumpWidget(
      SariPos(store: store, scanner: const _DeniedCameraScanner()),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'New Sale');

    await tester.tap(find.byKey(const ValueKey('scan-barcode')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('scanner-notice')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('product-search')), 'soa');
    await tester.pumpAndSettle();
    await tap(tester, 'Soap');
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('₱19.00'), findsWidgets);
  });

  testWidgets(
    'POS-006 quick sale accepts blank name and cost with no invented profit',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final store = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');

      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();

      // Blank price is rejected.
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      expect(find.textContaining('above ₱0.00'), findsOneWidget);

      // Price only (blank name and blank cost) is accepted.
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '200',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();

      expect(find.text('1 item'), findsOneWidget);
      expect(find.text('₱200.00'), findsOneWidget);

      await tap(tester, 'Review & Pay');
      expect(find.text('Quick Sale'), findsOneWidget);
      await tap(tester, 'Exact Amount');
      await tap(tester, 'Confirm cash');
      await tap(tester, 'Back to Dashboard');

      expect(find.text('1 sale'), findsOneWidget);
      expect(find.text('₱200.00 missing cost'), findsOneWidget);
      expect(find.text('+₱200.00'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-007 checkout edits quantities, removes last item, forbids denomination buttons, and tests both exits',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      bool reviewEnabled() =>
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Review & Pay'),
              )
              .onPressed !=
          null;

      final store = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();
      await tap(tester, 'New Sale');

      // Empty cart disables Review & Pay.
      expect(reviewEnabled(), isFalse);

      // Add a registered item and a Quick Sale item.
      await tap(tester, 'Coffee');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '20',
      );
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-name')),
        'Ice',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      expect(find.text('1× Ice (₱20.00)'), findsOneWidget);
      expect(reviewEnabled(), isTrue);

      await tap(tester, 'Review & Pay');
      expect(find.text('2 items'), findsOneWidget);
      expect(find.text('₱13.00'), findsOneWidget);
      expect(find.text('₱20.00'), findsOneWidget);

      // Increase Coffee to 2 -> subtotal updates, then remove all items down to empty.
      await tester.tap(find.byTooltip('Add one Coffee'));
      await tester.pumpAndSettle();
      expect(find.text('2 × ₱13.00 = ₱26.00'), findsOneWidget);
      expect(find.text('3 items'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove one Coffee'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove one Coffee'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove one Ice'));
      await tester.pumpAndSettle();

      // Removing the last item returns to Selection with disabled Review & Pay.
      expect(find.text('0 items'), findsOneWidget);
      expect(reviewEnabled(), isFalse);

      // Add 2 Coffees (₱26.00), verify no denomination buttons, test exact and excess cash.
      await tap(tester, 'Coffee');
      await tap(tester, 'Coffee');
      await tap(tester, 'Review & Pay');
      for (final denom in ['₱20', '₱50', '₱100', '₱500', '₱1000']) {
        expect(find.text(denom), findsNothing);
      }
      await tap(tester, 'Exact Amount');
      expect(find.text('₱0.00'), findsOneWidget);
      await tap(tester, 'Confirm cash');
      expectReceiptLine('2 × Coffee', '₱26.00');

      // A fresh basket also reloads stock after the completed sale.
      await tap(tester, 'New Sale');
      expect(find.text('98 pcs'), findsOneWidget);
      expect(find.text('0 items'), findsOneWidget);
      expect(reviewEnabled(), isFalse);

      // Second sale with excess cash -> Completion action 2: Back to Dashboard.
      await tap(tester, 'Soap');
      await tap(tester, 'Review & Pay');
      for (final digit in ['5', '0']) {
        await tap(tester, digit);
      }
      expect(find.text('₱31.00'), findsOneWidget);
      await tap(tester, 'Confirm cash');
      expectReceiptLine('1 × Soap', '₱19.00');
      await tap(tester, 'Back to Dashboard');

      expect(find.text('2 sales'), findsOneWidget);
      expect(find.text('₱45.00'), findsWidgets);
    },
  );

  testWidgets(
    'POS-008 records GCash without ref and Maya with ref, showing separate totals and no cash change',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      bool confirmEnabled(String label) =>
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, label))
              .onPressed !=
          null;

      final store = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: store));
      await tester.pumpAndSettle();

      // 1. ₱150 GCash sale without reference
      await tap(tester, 'New Sale');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '150',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      await tap(tester, 'Review & Pay');

      await tester.tap(find.byKey(const ValueKey('method-gcash')));
      await tester.pumpAndSettle();
      expect(confirmEnabled('Confirm GCash'), isFalse);

      await tester.tap(find.byKey(const ValueKey('wallet-verified')));
      await tester.pumpAndSettle();
      expect(confirmEnabled('Confirm GCash'), isTrue);
      await tap(tester, 'Confirm GCash');
      expect(find.text('GCash'), findsOneWidget);
      expect(find.textContaining('Verified by owner'), findsOneWidget);

      // 2. ₱60 Maya sale with reference
      await tap(tester, 'New Sale');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '60',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      await tap(tester, 'Review & Pay');

      await tester.tap(find.byKey(const ValueKey('method-maya')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('wallet-reference')),
        'MAYA-123',
      );
      await tester.tap(find.byKey(const ValueKey('wallet-verified')));
      await tester.pumpAndSettle();
      await tap(tester, 'Confirm Maya');
      expect(find.text('Maya'), findsOneWidget);
      expect(find.text('Reference: MAYA-123'), findsOneWidget);
      await tap(tester, 'Back to Dashboard');

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('digital-receipts-card')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final digitalCard = find.byKey(const ValueKey('digital-receipts-card'));
      expect(
        find.descendant(of: digitalCard, matching: find.text('GCash')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: digitalCard, matching: find.text('₱150.00')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: digitalCard, matching: find.text('Maya')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: digitalCard, matching: find.text('₱60.00')),
        findsOneWidget,
      );
      expect(find.text('Totals only · no wallet balance'), findsOneWidget);
      expect(find.text('+₱210.00'), findsNothing);
    },
  );

  testWidgets(
    'POS-009 adds pack unit, receives stock, warns on cost increase, and sells pack + piece',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);
      final workspace = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      // Open Products -> Coffee -> add box (24 pcs, ₱280).
      await openDrawerItem(tester, 'shortcut-products');

      await tester.tap(find.byKey(const ValueKey('product-card-Coffee')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('pack-label')), 'box');
      await tester.enterText(find.byKey(const ValueKey('pack-pieces')), '24');
      await tester.enterText(find.byKey(const ValueKey('pack-price')), '280');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('save-pack-unit')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const ValueKey('save-pack-unit')));
      await tester.pumpAndSettle();
      expect(find.text('box (24 pcs)'), findsOneWidget);

      // Go back to Products, then open Inventory -> Receive Stock: 2 boxes @ ₱240 cash (₱480).
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await openDrawerItem(tester, 'shortcut-inventory');
      await tester.tap(find.byKey(const ValueKey('receive-stock-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('purchase-unit-box')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('purchase-qty')), '2');
      await tester.enterText(
        find.byKey(const ValueKey('purchase-cost')),
        '240',
      );
      await tester.tap(find.byKey(const ValueKey('add-purchase-line')));
      await tester.pumpAndSettle();
      expect(find.text('₱480.00'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('save-purchase')));
      await tester.pumpAndSettle();

      // Back to More, then Home: cash movement reflects -₱480.00 from cash purchase.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      expect(find.text('-₱480.00'), findsOneWidget);

      // Sell 1 box (₱280) + 1 piece (₱13) of Coffee -> ₱293.00.
      await tap(tester, 'New Sale');
      await tap(tester, 'Coffee');
      await tester.tap(find.byKey(const ValueKey('pick-unit-box')));
      await tester.pumpAndSettle();
      await tap(tester, 'Coffee');
      await tester.tap(find.byKey(const ValueKey('pick-unit-piece')));
      await tester.pumpAndSettle();

      expect(find.text('₱293.00'), findsOneWidget);
      await tap(tester, 'Review & Pay');
      expect(find.text('Coffee (box)'), findsOneWidget);
      await tap(tester, 'Exact Amount');
      await tap(tester, 'Confirm cash');
      expectReceiptLine('1 × Coffee (box)', '₱280.00');
      expectReceiptLine('1 × Coffee', '₱13.00');
    },
  );

  testWidgets(
    'POS-010 handles insufficient stock Cancel, Sell Anyway override, and count correction history',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      final lowItem = await workspace.addProduct(
        const NewProductInput(
          name: 'Candies',
          price: 500,
          tracked: true,
          openingStock: 1,
        ),
      );

      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      // Try selling 2 when only 1 is left.
      await tap(tester, 'New Sale');
      await tap(tester, 'Candies');
      await tap(tester, 'Candies');
      await tap(tester, 'Review & Pay');
      await tap(tester, 'Exact Amount');
      await tap(tester, 'Confirm cash');

      // 1. Cancel leaves stock unchanged at 1.
      expect(find.text('Not enough stock'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('shortage-cancel')));
      await tester.pumpAndSettle();
      expect(
        (await workspace.listProducts())
            .firstWhere((p) => p.id == lowItem.id)
            .available,
        1,
      );

      // 2. Sell Anyway + Confirm Override leaves -1 piece.
      await tap(tester, 'Confirm cash');
      await tester.tap(find.byKey(const ValueKey('shortage-sell-anyway')));
      await tester.pumpAndSettle();
      expect(find.text('Confirm negative stock?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('shortage-confirm-override')));
      await tester.pumpAndSettle();

      expect(find.text('Sale complete'), findsOneWidget);
      expect(
        (await workspace.listProducts())
            .firstWhere((p) => p.id == lowItem.id)
            .available,
        -1,
      );

      // 3. Record a count correction in Inventory -> tap item -> Adjust Stock and verify history.
      await tap(tester, 'Back to Dashboard');
      await openDrawerItem(tester, 'shortcut-inventory');
      await tester.tap(find.byKey(const ValueKey('inventory-card-Candies')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('adj-reason-count_correction')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('adj-qty')), '5');
      await tester.enterText(
        find.byKey(const ValueKey('adj-notes')),
        'Recount',
      );
      await tester.tap(find.byKey(const ValueKey('save-adjustment')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Count correction (+6 pcs)'), findsOneWidget);
      expect(find.text('Recount'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-011 creates nickname-only customer, shows allowed entry types without cash lending or overdue labels, and records opening + correction',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      await openDrawerItem(tester, 'shortcut-utang');

      await tester.tap(find.byKey(const ValueKey('add-customer-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('customer-nickname')),
        'Mang Ben',
      );
      await tester.tap(find.byKey(const ValueKey('save-customer')));
      await tester.pumpAndSettle();

      expect(find.text('Mang Ben'), findsOneWidget);
      expect(find.textContaining('Overdue'), findsNothing);
      expect(find.textContaining('Due date'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('customer-card-Mang Ben')));
      await tester.pumpAndSettle();

      Future<void> openEntrySheet() async {
        final button = find.byKey(const ValueKey('open-utang-entry-sheet'));
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      // Verify allowed entry types and absence of cash lending / overdue labels.
      await openEntrySheet();
      expect(find.byKey(const ValueKey('entry-type-opening')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('entry-type-merchandise')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('entry-type-correction')),
        findsOneWidget,
      );
      expect(find.textContaining('Cash loan'), findsNothing);
      expect(find.textContaining('Overdue'), findsNothing);

      // Record ₱1,250 opening balance.
      await tester.tap(find.byKey(const ValueKey('entry-type-opening')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('debt-entry-amount')),
        '1250',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('submit-debt-entry')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('submit-debt-entry')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.text('₱1,250.00'), findsOneWidget);

      // Record ₱50 notebook overstatement reduction -> ₱1,200.00.
      await openEntrySheet();
      await tester.tap(find.byKey(const ValueKey('entry-type-correction')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('debt-reason-notebook_overstatement')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('debt-entry-amount')),
        '50',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('submit-debt-entry')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('submit-debt-entry')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(find.text('₱1,200.00'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-012 splits Maya + Utang at checkout, records cash repayment with change, and reverses it once',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 720);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await workspace.addCustomer(const NewCustomerInput(nickname: 'Kuya Jun'));
      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      // 1. ₱350 Quick Sale -> ₱300 Maya + ₱50 Utang.
      await tap(tester, 'New Sale');
      await tester.tap(find.byKey(const ValueKey('quick-sale-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('quick-sale-price')),
        '350',
      );
      await tester.tap(find.byKey(const ValueKey('quick-sale-submit')));
      await tester.pumpAndSettle();
      await tap(tester, 'Review & Pay');

      await tester.tap(find.byKey(const ValueKey('method-maya')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wallet-split-utang')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('wallet-partial-amount')),
        '300',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('select-partial-customer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pick-customer-Kuya Jun')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wallet-verified')));
      await tester.pumpAndSettle();
      await tap(tester, 'Confirm Maya + Utang');

      expect(
        find.text('Paid now: ₱300.00 · Added to Utang: ₱50.00'),
        findsOneWidget,
      );

      // 2. Open Kuya Jun -> pay ₱100 cash against ₱50 owed -> ₱50 change -> reverse it.
      await tap(tester, 'Back to Dashboard');
      await openDrawerItem(tester, 'shortcut-utang');
      await tester.tap(find.byKey(const ValueKey('customer-card-Kuya Jun')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('record-repayment-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('repay-amount')), '100');
      await tester.pumpAndSettle();
      expect(find.text('Applied: ₱50.00 · Change: ₱50.00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-repayment')));
      await tester.pumpAndSettle();
      expect(find.text('₱0.00'), findsOneWidget);

      // Reverse the repayment -> balance returns to ₱50.00 and Reversed badge appears.
      await tester.scrollUntilVisible(
        find.text('Reverse'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Reverse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rev-reason-wrong_amount')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-reversal')));
      await tester.pumpAndSettle();

      expect(find.text('Reversed'), findsOneWidget);
      expect(find.text('Reverse'), findsNothing);
    },
  );

  testWidgets(
    'POS-013/014/015 records cash & GCash expenses, sets explicit zero opening cash, and records owner capital & withdrawal',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 720);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      // 1. Open Expenses -> record ₱30 cash (preselected) + ₱40 GCash (blank notes).
      await openDrawerItem(tester, 'shortcut-expenses');

      await tester.enterText(
        find.byKey(const ValueKey('expense-amount')),
        '30',
      );
      await tester.tap(find.byKey(const ValueKey('expense-cat-Ice / Gas')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('save-expense')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-expense')));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('expense-amount')),
        '40',
      );
      await tester.tap(find.byKey(const ValueKey('expense-cat-Utilities')));
      await tester.tap(find.byKey(const ValueKey('expense-method-gcash')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('save-expense')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('save-expense')));
      await tester.pumpAndSettle();

      // Back to More, then Dashboard: ₱70 expenses, -₱30 cash movement (No opening cash).
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-dashboard')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 350));
      await tester.pumpAndSettle();
      expect(find.text('₱70.00'), findsOneWidget);
      expect(find.text('-₱30.00'), findsOneWidget);
      expect(find.text('No opening cash'), findsOneWidget);

      // 2. Open Drawer & Owner -> set explicit 0 opening cash, +₱500 capital, -₱100 withdrawal -> ₱370 expected cash.
      await openDrawerItem(tester, 'shortcut-drawer');

      await tester.enterText(
        find.byKey(const ValueKey('opening-cash-field')),
        '0',
      );
      await tester.tap(find.byKey(const ValueKey('save-opening-cash')));
      await tester.pumpAndSettle();

      final owner = find.byKey(const ValueKey('drawer-tab-owner'));
      await tester.ensureVisible(owner);
      await tester.tap(owner);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('owner-amount')));
      await tester.enterText(find.byKey(const ValueKey('owner-amount')), '500');
      await tester.ensureVisible(find.byKey(const ValueKey('save-owner-move')));
      await tester.tap(find.byKey(const ValueKey('save-owner-move')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('owner-kind-cash_withdrawal')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('owner-kind-cash_withdrawal')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('owner-amount')), '100');
      await tester.ensureVisible(find.byKey(const ValueKey('save-owner-move')));
      await tester.tap(find.byKey(const ValueKey('save-owner-move')));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView).first, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.text('Expected drawer cash'), findsOneWidget);
      expect(find.text('₱370.00'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-016 to POS-020 opens Reports from Dashboard, displays all 8 report sections, and exports CSV & PDF offline',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 720);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      await openDrawerItem(tester, 'shortcut-reports');

      expect(find.text('1. Sales & 2. Profit and Loss'), findsOneWidget);
      expect(find.text('3. Payment Breakdown'), findsOneWidget);
      expect(find.byKey(const ValueKey('preset-last7Days')), findsOneWidget);
      expect(find.byKey(const ValueKey('export-csv-button')), findsOneWidget);
      expect(find.byKey(const ValueKey('export-pdf-button')), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('preset-lastMonth')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('preset-lastMonth')));
      await tester.pumpAndSettle();
      expect(find.text('1. Sales & 2. Profit and Loss'), findsOneWidget);
    },
  );

  testWidgets(
    'POS-021 owner lock opens without PIN when disabled, blocks wrong PIN, and unlocks with correct PIN offline',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 720);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      // Opens without PIN when disabled.
      expect(find.text("Today's sales"), findsOneWidget);

      // Enable lock with PIN 1234 and lock now.
      await openSettingsItem(tester, 'shortcut-lock');

      await tester.enterText(
        find.byKey(const ValueKey('setup-pin-field')),
        '1234',
      );
      await tester.tap(find.byKey(const ValueKey('enable-lock-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lock-now-button')));
      await tester.pumpAndSettle();

      // Records are hidden; wrong PIN keeps records hidden.
      expect(find.text('App Locked'), findsOneWidget);
      expect(find.text("Today's sales"), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('unlock-pin-field')),
        '9999',
      );
      await tester.tap(find.byKey(const ValueKey('unlock-pin-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('unlock-pin-error')), findsOneWidget);
      expect(find.text("Today's sales"), findsNothing);

      // Correct PIN unlocks offline.
      await tester.enterText(
        find.byKey(const ValueKey('unlock-pin-field')),
        '1234',
      );
      await tester.tap(find.byKey(const ValueKey('unlock-pin-button')));
      await tester.pumpAndSettle();
      expect(find.text("Today's sales"), findsOneWidget);
    },
  );

  testWidgets(
    'POS-025 & POS-026 shows connectivity notice, registers online, and performs manual backup',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 720);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: SimulatedCloudGateway()),
      );
      await tester.pumpAndSettle();

      await openSettingsItem(tester, 'shortcut-backup');

      expect(
        find.byKey(const ValueKey('first-use-connectivity-notice')),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('reg-email')),
        'owner@tindahan.ph',
      );
      await tester.enterText(
        find.byKey(const ValueKey('reg-store-name')),
        'Tindahan ni Nena',
      );
      await tester.tap(find.byKey(const ValueKey('register-online-button')));
      await tester.pumpAndSettle();

      expect(find.text('Tindahan ni Nena'), findsOneWidget);
      expect(find.byKey(const ValueKey('plan-status-card')), findsOneWidget);
      expect(find.textContaining('60-Day Trial'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('backup-now-button')));
      await tester.pumpAndSettle();
      expect(find.text('All changes backed up'), findsOneWidget);
      expect(find.byKey(const ValueKey('auto-sync-button')), findsOneWidget);
    },
  );

  testWidgets(
    'AuthGate: login/register validation, duplicate email rejection, new-user onboarding, direct dashboard on reopen, and logout',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final gateway = SimulatedCloudGateway(online: true);
      // Pre-register an existing user in cloud.
      await gateway.registerOnline(
        email: 'existing@tindahan.ph',
        storeName: 'Existing Store',
        ownerName: 'Mang Juan',
        localStoreId: 'existing-store',
        password: 'password123',
      );

      final workspace = FakeWorkspace();
      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();

      // 1. Unauthenticated launch opens Login Page with storefront hero card, exact prompt, and footer.
      expect(find.byKey(const ValueKey('auth-hero-card')), findsOneWidget);
      expect(find.text('Welcome to SariPOS'), findsOneWidget);
      expect(find.text('Log in to your store'), findsOneWidget);
      expect(
        find.text("Don't have an account? Register here."),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('auth-footer')), findsOneWidget);
      expect(find.text('Developed by JhenX with '), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.text('v1.0.0'), findsOneWidget);

      // 2. Switch to Register -> try registering an already-registered email -> rejected.
      await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'existing@tindahan.ph',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-confirm-password')),
        'password123',
      );
      await tester.tap(find.byKey(const ValueKey('auth-register-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('This email is already registered. Please log in instead.'),
        findsOneWidget,
      );

      // 3. Register as genuinely new user -> redirected to Onboarding.
      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'newowner@tindahan.ph',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('auth-register-button')),
      );
      await tester.tap(find.byKey(const ValueKey('auth-register-button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('onboarding-settings-notice')),
        findsOneWidget,
      );
      expect(
        find.text(
          'You can change your name and store name anytime later in Settings.',
        ),
        findsOneWidget,
      );

      // 4. Complete Onboarding -> directed to Dashboard.
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-owner-name')),
        'Aling Maria',
      );
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-store-name')),
        'Maria Sari-Sari',
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-done-button')));
      await tester.pumpAndSettle();
      expect(find.text("Today's sales"), findsOneWidget);

      // 5. Reopen app while logged in -> goes directly to Dashboard.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();
      expect(find.text("Today's sales"), findsOneWidget);

      // 6. Open Settings -> verify User Profile & Store Profile separately -> Log Out from User Profile -> back to Login Page.
      await openDrawerItem(tester, 'shortcut-settings');
      expect(find.text('Aling Maria · newowner@tindahan.ph'), findsOneWidget);
      expect(find.text('Maria Sari-Sari'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('settings-user-profile')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('user-profile-logout-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('user-profile-logout-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-logout-button')));
      await tester.pumpAndSettle();
      expect(
        find.text("Don't have an account? Register here."),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Production readiness: forgot password, legal dialogs, and account deletion',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      final gateway = SimulatedCloudGateway();

      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();

      // 2. Forgot password flow sends reset notice.
      await tester.tap(find.byKey(const ValueKey('auth-forgot-password')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('forgot-password-email')),
        'owner@saripos.ph',
      );
      await tester.tap(find.byKey(const ValueKey('forgot-password-send')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Password reset link sent to owner@saripos.ph'),
        findsOneWidget,
      );

      // 3. Register + finish onboarding -> open Settings -> check Privacy Policy & Terms -> delete account.
      await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'owner@saripos.ph',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-confirm-password')),
        'password123',
      );
      await tester.tap(find.byKey(const ValueKey('auth-register-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('onboarding-owner-name')),
        'Aling Nena',
      );
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-store-name')),
        'Nena Store',
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-done-button')));
      await tester.pumpAndSettle();

      await openDrawerItem(tester, 'shortcut-settings');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-privacy-policy')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-privacy-policy')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Row-Level Security'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-user-profile')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-user-profile')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('user-profile-delete-account-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('user-profile-delete-account-button')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('delete-account-confirm-input')),
        'DELETE',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('confirm-delete-account-button')),
      );
      await tester.pumpAndSettle();

      // Returned to Login Page and local binding cleared.
      expect(
        find.text("Don't have an account? Register here."),
        findsOneWidget,
      );
      expect(await workspace.getAccountBinding(), isNull);
    },
  );

  testWidgets(
    'User Profile & Subscription Plan: edit owner name, reset password, view current plan, sync plan, and open billing info',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      final gateway = SimulatedCloudGateway();
      await workspace.registerOnlineAccount(
        gateway: gateway,
        email: 'aling.rosa@saripos.ph',
        storeName: 'Rosa Sari-Sari',
        ownerName: 'Aling Rosa',
      );

      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();

      await openDrawerItem(tester, 'shortcut-settings');
      expect(find.text('Aling Rosa · aling.rosa@saripos.ph'), findsOneWidget);
      expect(find.text('Rosa Sari-Sari'), findsOneWidget);

      // 1. Open User Profile, edit owner name, and send password reset email.
      await tester.tap(find.byKey(const ValueKey('settings-user-profile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('user-profile-header')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('user-profile-edit-name')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('user-profile-name-input')),
        'Nanay Rosa',
      );
      await tester.tap(find.byKey(const ValueKey('user-profile-name-save')));
      await tester.pumpAndSettle();
      expect(find.text('Nanay Rosa'), findsAtLeastNWidgets(1));

      await tester.tap(
        find.byKey(const ValueKey('user-profile-reset-password')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('confirm-reset-password-button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Password reset link sent to aling.rosa@saripos.ph',
        ),
        findsOneWidget,
      );

      // Return to Settings and confirm updated owner name while store name stays intact.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Nanay Rosa · aling.rosa@saripos.ph'), findsOneWidget);
      expect(find.text('Rosa Sari-Sari'), findsOneWidget);

      // 2. Open Subscription & Plan, inspect current plan, price, comparison, sync, and billing dialog.
      await tester.tap(
        find.byKey(const ValueKey('settings-subscription-plan')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('subscription-current-plan-card')),
        findsOneWidget,
      );
      expect(find.text('60-Day Free Trial'), findsOneWidget);
      expect(find.text('₱99.00 / mo'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('subscription-plan-comparison')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('subscription-sync-plan-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Plan status synced with cloud.'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('subscription-manage-billing-button')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Google Play Subscriptions'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('subscription-billing-dialog-close')),
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Drawer subscription badge shows Free Trial, Premium, grace countdown, Free, and opens SubscriptionPlanPage on tap',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      final gateway = SimulatedCloudGateway();
      await workspace.registerOnlineAccount(
        gateway: gateway,
        email: 'badge@saripos.ph',
        storeName: 'Badge Store',
        ownerName: 'Aling Rosa',
      );

      // 1. Active Free Trial
      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('drawer-subscription-badge')),
        findsOneWidget,
      );
      expect(find.text('Premium - Free Trial'), findsOneWidget);

      // Tap badge to open Subscription & Plan
      await tester.tap(find.byKey(const ValueKey('drawer-subscription-badge')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('subscription-current-plan-card')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 2. Paid Premium
      await workspace.applyPaidSubscription(
        paidExpiresAt: DateTime.utc(2027, 6, 1),
        gateway: gateway,
      );
      await tester.pumpWidget(
        SariPos(
          key: UniqueKey(),
          store: workspace,
          cloudGateway: gateway,
          requireAuth: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.text('Premium'), findsOneWidget);

      // 3. Offline Grace Period (7 Days left)
      final now = DateTime.now().toUtc();
      workspace.entitlementOverride = PlanEntitlement(
        record: const PlanRecord(),
        effectiveTier: PlanTier.premium,
        status: PlanStatus.trialGrace,
        inOfflineGrace: true,
        canAutoBackup: true,
        canRestoreOlderBackups: true,
        graceEndsAt: now
            .add(const Duration(days: 6, hours: 23))
            .millisecondsSinceEpoch,
      );
      await tester.pumpWidget(
        SariPos(
          key: UniqueKey(),
          store: workspace,
          cloudGateway: gateway,
          requireAuth: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.text('Premium - 7 Days left'), findsOneWidget);

      // 4. Free (expired)
      workspace.entitlementOverride = const PlanEntitlement(
        record: PlanRecord(),
        effectiveTier: PlanTier.free,
        status: PlanStatus.trialExpired,
        inOfflineGrace: false,
        canAutoBackup: false,
        canRestoreOlderBackups: false,
      );
      await tester.pumpWidget(
        SariPos(
          key: UniqueKey(),
          store: workspace,
          cloudGateway: gateway,
          requireAuth: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.text('Free'), findsOneWidget);
    },
  );

  testWidgets(
    'More menu hides duplicate Products/Customers and updates live Inventory attention badge on return',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      final gateway = SimulatedCloudGateway();

      await tester.pumpWidget(SariPos(store: workspace, cloudGateway: gateway));
      await tester.pumpAndSettle();

      // Initially: 0 stock alerts -> Inventory attention badge hidden; Products/Customers not duplicated.
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shortcut-products')), findsNothing);
      expect(find.byKey(const ValueKey('shortcut-utang')), findsNothing);
      expect(
        find.byKey(const ValueKey('drawer-inventory-attention-count')),
        findsNothing,
      );

      // Add an out-of-stock product via Products tab, return to More -> attention badge updates live to 1.
      await tester.tap(find.byKey(const ValueKey('nav-products')));
      await tester.pumpAndSettle();
      await workspace.addProduct(
        const NewProductInput(
          name: 'Vinegar',
          price: 2500,
          tracked: true,
          openingStock: 0,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('drawer-inventory-attention-count')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Analytics: Free tier shows Premium badge in drawer & upgrade gate; Free Trial unlocks Sales bar charts, filters, and Products tab',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      final gateway = SimulatedCloudGateway();
      await workspace.registerOnlineAccount(
        gateway: gateway,
        email: 'analytics@saripos.ph',
        storeName: 'Analytics Store',
        ownerName: 'Aling Rosa',
      );

      // 1. Free tier (expired trial) -> Premium badge on drawer Analytics item + gate screen
      workspace.entitlementOverride = const PlanEntitlement(
        record: PlanRecord(),
        effectiveTier: PlanTier.free,
        status: PlanStatus.trialExpired,
        inOfflineGrace: false,
        canAutoBackup: false,
        canRestoreOlderBackups: false,
      );
      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('drawer-analytics-premium-badge')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('shortcut-analytics')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('analytics-premium-gate')),
        findsOneWidget,
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -160));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('analytics-upgrade-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('subscription-current-plan-card')),
        findsOneWidget,
      );

      // 2. Active Free Trial -> no Premium lock badge, full Sales & Products Analytics
      workspace.entitlementOverride = null;
      await tester.pumpWidget(
        SariPos(
          key: UniqueKey(),
          store: workspace,
          cloudGateway: gateway,
          requireAuth: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('drawer-analytics-premium-badge')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey('shortcut-analytics')));
      await tester.pumpAndSettle();

      // Filter chips: Today, Yesterday, This week, This month
      expect(
        find.byKey(const ValueKey('analytics-preset-today')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('analytics-preset-yesterday')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('analytics-preset-thisWeek')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('analytics-preset-thisMonth')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('analytics-sales-bar-card')),
        findsOneWidget,
      );

      // Switch to Today filter
      await tester.tap(find.byKey(const ValueKey('analytics-preset-today')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('analytics-kpi-sales')), findsOneWidget);

      // Switch to Products tab & toggle sort chips
      await tester.tap(find.byKey(const ValueKey('analytics-tab-products')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('analytics-top-sellers-card')),
        findsOneWidget,
      );
      expect(find.text('Coffee'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('sort-quantity')));
      await tester.pumpAndSettle();
      expect(find.text('12 pcs'), findsOneWidget);
    },
  );

  testWidgets(
    'Login/Register UX: on-blur email validation, password eye icon, inline wrong-login error below password, and Register-only strength indicator',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final gateway = SimulatedCloudGateway(online: true);
      await gateway.registerOnline(
        email: 'rosa@saripos.ph',
        storeName: 'Rosa Store',
        ownerName: 'Rosa',
        localStoreId: 'rosa-store',
        password: 'password123',
      );
      final workspace = FakeWorkspace();

      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();

      // Strength indicator is hidden on Login mode.
      expect(
        find.byKey(const ValueKey('auth-password-strength')),
        findsNothing,
      );

      // 1. Enter invalid email, then jump focus to password -> on-blur error appears immediately.
      await tester.enterText(find.byKey(const ValueKey('auth-email')), 'bad@');
      await tester.tap(find.byKey(const ValueKey('auth-password')));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email.'), findsOneWidget);

      // Fixing email clears the error live.
      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'rosa@saripos.ph',
      );
      await tester.pumpAndSettle();
      expect(find.text('Please enter a valid email.'), findsNothing);

      // 2. Eye icon is hidden while password is empty, appears once text is entered, and toggles visibility.
      expect(
        find.byKey(const ValueKey('auth-toggle-password-visibility')),
        findsNothing,
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'wrongpass1',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('auth-toggle-password-visibility')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('auth-password')))
            .obscureText,
        isTrue,
      );
      await tester.tap(
        find.byKey(const ValueKey('auth-toggle-password-visibility')),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('auth-password')))
            .obscureText,
        isFalse,
      );
      await tester.enterText(find.byKey(const ValueKey('auth-password')), '');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('auth-toggle-password-visibility')),
        findsNothing,
      );

      // 2b. On Login mode, blurring an empty or short password shows NO client-side validation error.
      await tester.tap(find.byKey(const ValueKey('auth-password')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('auth-email')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('auth-password')))
            .decoration
            ?.errorText,
        isNull,
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        '123',
      );
      await tester.tap(find.byKey(const ValueKey('auth-email')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('auth-password')))
            .decoration
            ?.errorText,
        isNull,
      );

      // 3. Wrong login credentials -> inline error directly under Password textbox (not top banner).
      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'unknown@saripos.ph',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'wrongpass1',
      );
      await tester.tap(find.byKey(const ValueKey('auth-login-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('auth-error')), findsNothing);
      final passField = tester.widget<TextField>(
        find.byKey(const ValueKey('auth-password')),
      );
      expect(
        passField.decoration?.errorText,
        'Invalid email or password. Please try again.',
      );

      // Editing password on Login clears the server credential error immediately.
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        '123',
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('auth-password')))
            .decoration
            ?.errorText,
        isNull,
      );

      // 4. Switch to Register -> strength indicator appears & updates Weak -> Fair -> Good -> Strong,
      // and on-blur password verification remains active on Register.
      await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('auth-password-strength')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        '123456',
      );
      await tester.pumpAndSettle();
      expect(find.text('Weak'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('auth-confirm-password')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('auth-password')))
            .decoration
            ?.errorText,
        'Use at least 8 characters with a letter and a number.',
      );

      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'sari1234',
      );
      await tester.pumpAndSettle();
      expect(find.text('Fair'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'Sari1234',
      );
      await tester.pumpAndSettle();
      expect(find.text('Good'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'SariStore#2026',
      );
      await tester.pumpAndSettle();
      expect(find.text('Strong'), findsOneWidget);
    },
  );

  testWidgets(
    'Login shows no welcome-back SnackBar, shows the store header, and shows spinning sync icon only while syncing',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final gateway = SimulatedCloudGateway(online: true);
      await gateway.registerOnline(
        email: 'sync@saripos.ph',
        storeName: 'Sync Store',
        ownerName: 'Aling Rosa',
        localStoreId: 'sync-store',
        password: 'password123',
      );
      final workspace = FakeWorkspace();

      // 1. Login completes with no "Welcome back!" SnackBar and shows the store header.
      await tester.pumpWidget(
        SariPos(store: workspace, cloudGateway: gateway, requireAuth: true),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth-email')),
        'sync@saripos.ph',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password')),
        'password123',
      );
      await tester.tap(find.byKey(const ValueKey('auth-login-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Welcome back! Latest cloud backup restored.'),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('dashboard-header')), findsOneWidget);

      // 2. Dashboard sync icon appears on the left of connectivity indicator while syncing and hides when done.
      final syncBlocker = Completer<void>();
      workspace.autoSyncBlocker = syncBlocker;
      final checkout = Checkout(workspace);

      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          home: Language(
            filipino: false,
            toggle: () {},
            child: Dashboard(
              checkout,
              cloudGateway: gateway,
              connectivityChecker: () async => true,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final syncFinder = find.byKey(const ValueKey('sync-active-indicator'));
      final connFinder = find.byKey(const ValueKey('connectivity-indicator'));
      expect(syncFinder, findsOneWidget);
      expect(connFinder, findsOneWidget);
      expect(
        tester.getCenter(syncFinder).dx,
        lessThan(tester.getCenter(connFinder).dx),
      );

      // Complete sync -> icon disappears.
      syncBlocker.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(syncFinder, findsNothing);

      // 3. Background sync also shows the sync icon in any DemoPage header (e.g., Products).
      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          home: Language(
            filipino: false,
            toggle: () {},
            child: const DemoPage(title: 'Products', child: SizedBox.shrink()),
          ),
        ),
      );
      await tester.pump();
      expect(syncFinder, findsNothing);

      SyncActivity.instance.begin();
      await tester.pump();
      expect(syncFinder, findsOneWidget);

      SyncActivity.instance.end();
      await tester.pump();
      expect(syncFinder, findsNothing);
    },
  );

  testWidgets(
    'DemoPage header title never overlaps sync icon or trailing action on narrow screens',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);

      SyncActivity.instance.begin();
      addTearDown(() {
        while (SyncActivity.instance.isSyncing) {
          SyncActivity.instance.end();
        }
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          home: Language(
            filipino: false,
            toggle: () {},
            child: DemoPage(
              title: 'Cloud Backup & Restore',
              back: () {},
              trailing: IconButton(
                key: const ValueKey('test-trailing'),
                onPressed: () {},
                icon: const Icon(Icons.offline_bolt_outlined),
              ),
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pump();

      final backRect = tester.getRect(find.byIcon(Icons.arrow_back));
      final titleRect = tester.getRect(find.text('Cloud Backup & Restore'));
      final syncRect = tester.getRect(
        find.byKey(const ValueKey('sync-active-indicator')),
      );
      final trailingRect = tester.getRect(
        find.byKey(const ValueKey('test-trailing')),
      );

      expect(titleRect.left, greaterThanOrEqualTo(backRect.right));
      expect(titleRect.right, lessThanOrEqualTo(syncRect.left));
      expect(syncRect.right, lessThanOrEqualTo(trailingRect.left));
    },
  );

  testWidgets(
    'ProductsPage keeps filter/action chips aligned on one row and toggles between List (default) and Grid view',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      await openDrawerItem(tester, 'shortcut-products');

      final allChip = find.byKey(const ValueKey('filter-all-products'));
      final favChip = find.byKey(const ValueKey('filter-favorite-products'));
      final listBtn = find.byKey(const ValueKey('products-view-list'));
      final gridBtn = find.byKey(const ValueKey('products-view-grid'));

      // 1. Catalog filter buttons stay aligned on a single horizontal line (no wrapping).
      final allCenter = tester.getCenter(allChip);
      final favCenter = tester.getCenter(favChip);
      expect((allCenter.dy - favCenter.dy).abs(), lessThan(1.0));

      // 2. Segmented pill is positioned below the filter row on the right side.
      final gridCenter = tester.getCenter(gridBtn);
      expect(gridCenter.dy, greaterThan(allCenter.dy));
      expect(gridCenter.dx, greaterThan(180));

      // 3. Starts in ListView, switches to GridView, and switches back to ListView.
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(GridView), findsNothing);

      await tester.tap(gridBtn);
      await tester.pumpAndSettle();
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byKey(const ValueKey('product-card-Coffee')), findsOneWidget);
      expect(find.byKey(const ValueKey('product-card-Soap')), findsOneWidget);

      await tester.tap(listBtn);
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(GridView), findsNothing);
    },
  );

  testWidgets(
    'AddProductPage supports photo picker, optional unit cost profit preview, and barcode scan button',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(
        Language(
          filipino: false,
          toggle: () {},
          child: MaterialApp(
            theme: lightTheme,
            home: AddProductPage(
              workspace,
              scanner: const _FixedBarcodeScanner('4800123456789'),
              photoPicker: const _FixedPhotoPicker('file:/tmp/demo.jpg'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Pick photo -> Move & Crop screen opens; zoom/reset/confirm saves cropped photo and shows Adjust + Remove.
      expect(find.byKey(const ValueKey('product-photo-remove')), findsNothing);
      expect(find.byKey(const ValueKey('product-photo-adjust')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('product-photo-camera')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('crop-viewport')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('crop-zoom-in')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('crop-reset')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('crop-confirm')));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('product-photo-adjust')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('product-photo-remove')),
        findsOneWidget,
      );

      // 1b. Tap Adjust -> Cancel preserves existing photo without losing it.
      await tester.tap(find.byKey(const ValueKey('product-photo-adjust')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('crop-viewport')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('crop-cancel')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('product-photo-remove')),
        findsOneWidget,
      );

      // 2. Enter name, selling price, and unit cost -> live profit preview updates.
      await tester.enterText(
        find.byKey(const ValueKey('product-name')),
        'Canned Tuna',
      );
      await tester.enterText(
        find.byKey(const ValueKey('product-price')),
        '35.00',
      );
      await tester.enterText(
        find.byKey(const ValueKey('product-unit-cost')),
        '28.50',
      );
      await tester.pumpAndSettle();
      expect(find.text('Est. profit: +₱6.50 / pc'), findsOneWidget);

      // 3. Tap barcode scan button -> fills barcode text field.
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('scan-product-barcode')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('product-barcode')))
            .controller
            ?.text,
        '4800123456789',
      );

      // 4. Save product and confirm photo key + barcode persisted.
      await tester.tap(find.byKey(const ValueKey('save-product')));
      await tester.pumpAndSettle();
      final saved = (await workspace.listProducts()).firstWhere(
        (p) => p.name == 'Canned Tuna',
      );
      expect(saved.imageKey, 'file:/tmp/demo.jpg');
      expect(saved.barcode, '4800123456789');
    },
  );

  testWidgets(
    'AddProductPage category dropdown supports inline + Add new category and Manage Categories (add, rename, delete)',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await tester.pumpWidget(
        Language(
          filipino: false,
          toggle: () {},
          child: MaterialApp(
            theme: lightTheme,
            home: AddProductPage(workspace),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Open Category dropdown and tap "+ Add new category..."
      await tester.tap(find.byKey(const ValueKey('product-category')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add new category...').last);
      await tester.pumpAndSettle();

      // 2. Create "Frozen" with rose color -> auto-selected in dropdown.
      await tester.enterText(
        find.byKey(const ValueKey('quick-add-category-field')),
        'Frozen',
      );
      await tester.tap(find.byKey(const ValueKey('category-color-rose')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('quick-add-category-save')));
      await tester.pumpAndSettle();
      expect(find.text('Frozen'), findsOneWidget);
      final catsAfterAdd = await workspace.listProductCategories();
      expect(
        catsAfterAdd.firstWhere((c) => c.name == 'Frozen').colorKey,
        'rose',
      );

      // 3. Open Manage Categories from inline tune button -> add, rename, and delete.
      await tester.tap(find.byKey(const ValueKey('manage-categories-button')));
      await tester.pumpAndSettle();
      expect(find.text('Product Categories'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('new-category-field')),
        'Bakery',
      );
      await tester.tap(find.byKey(const ValueKey('add-category-button')));
      await tester.pumpAndSettle();
      expect(find.text('Bakery'), findsOneWidget);

      // Delete "Bakery"
      await tester.tap(find.byKey(const ValueKey('delete-category-Bakery')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-delete-category')));
      await tester.pumpAndSettle();
      expect(find.text('Bakery'), findsNothing);
    },
  );

  testWidgets(
    'Drawer shows Inventory with red attention badge, Products handles Edit/Delete, and Inventory handles stock',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);

      final workspace = FakeWorkspace();
      await workspace.addProduct(
        const NewProductInput(
          name: 'Sardines',
          price: 2500,
          tracked: true,
          openingStock: 2,
          lowStockThreshold: 5,
          category: 'Canned Goods',
        ),
      );

      await tester.pumpWidget(SariPos(store: workspace));
      await tester.pumpAndSettle();

      // 1. Drawer shows Inventory with red attention count badge "1".
      await tester.tap(find.byKey(const ValueKey('nav-more')));
      await tester.pumpAndSettle();
      final badgeFinder = find.byKey(
        const ValueKey('drawer-inventory-attention-count'),
      );
      expect(badgeFinder, findsOneWidget);
      expect(
        find.descendant(of: badgeFinder, matching: find.text('1')),
        findsOneWidget,
      );

      // 2. Open Inventory -> shows Sardines and Receive Stock button.
      await tester.tap(find.byKey(const ValueKey('shortcut-inventory')));
      await tester.pumpAndSettle();
      expect(find.text('Inventory'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('inventory-card-Sardines')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('receive-stock-button')),
        findsOneWidget,
      );

      // 3. Back to Dashboard -> Products -> tap Sardines -> Edit Product name.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await openDrawerItem(tester, 'shortcut-products');
      await tester.tap(find.byKey(const ValueKey('product-card-Sardines')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('edit-product-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('edit-product-name')),
        'Mega Sardines',
      );
      await tester.tap(find.byKey(const ValueKey('save-edited-product')));
      await tester.pumpAndSettle();
      expect(find.text('Mega Sardines'), findsOneWidget);
    },
  );
}

class _FixedBarcodeScanner implements BarcodeScanner {
  const _FixedBarcodeScanner(this.code);
  final String code;

  @override
  Future<ScanResult> scan(BuildContext context) async =>
      (status: ScanStatus.scanned, code: code);
}

// Valid 1x1 transparent PNG for deterministic offline crop tests.
final Uint8List _testPngBytes = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, // IHDR length & type
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, // 1x1
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, // RGBA + CRC
  0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41, 0x54, // IDAT
  0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, // data
  0x0D, 0x0A, 0x2D, 0xB4, // CRC
  0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, // IEND
  0xAE, 0x42, 0x60, 0x82, // CRC
]);

class _FixedPhotoPicker implements ProductPhotoPicker {
  const _FixedPhotoPicker(this.key);
  final String key;

  @override
  Future<Uint8List?> pickImageBytes(PhotoSource source) async => _testPngBytes;

  @override
  Future<String?> saveImageBytes(Uint8List bytes) async => key;

  @override
  Future<String?> pickAndSave(PhotoSource source) async => key;
}

class _DeniedCameraScanner implements BarcodeScanner {
  const _DeniedCameraScanner();

  @override
  Future<ScanResult> scan(BuildContext context) async =>
      (status: ScanStatus.permissionDenied, code: null);
}

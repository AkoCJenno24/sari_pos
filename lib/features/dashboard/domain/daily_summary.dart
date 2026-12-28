import '../../checkout/application/sale_store.dart';

class DailySummary {
  const DailySummary({
    required this.businessDate,
    this.saleCount = 0,
    this.salesTotal = 0,
    this.knownProfit = 0,
    this.unknownCostSales = 0,
    this.expensesTotal = 0,
    this.inventoryLosses = 0,
    this.cashMovement = 0,
    this.openingCash,
    this.closingCash,
    this.gcashTotal = 0,
    this.mayaTotal = 0,
    this.ownerCapitalIn = 0,
    this.ownerCashWithdrawals = 0,
    this.withdrawalInKind = 0,
    this.outstandingUtang = 0,
    this.lowStockCount = 0,
    this.outOfStockCount = 0,
    this.activeProductCount = 0,
    this.activeCustomerCount = 0,
    this.lastReceipt,
    this.lastReceiptBusinessDate,
    this.lastReceiptRecordedAt,
    this.lastReceiptMethod,
  });

  final String businessDate;
  final int saleCount;
  final int salesTotal;
  final int knownProfit;
  final int unknownCostSales;
  final int expensesTotal;
  final int inventoryLosses;
  final int cashMovement;
  final int? openingCash;
  final int? closingCash;
  final int gcashTotal;
  final int mayaTotal;
  final int ownerCapitalIn;
  final int ownerCashWithdrawals;
  final int withdrawalInKind;
  final int outstandingUtang;
  final int lowStockCount;
  final int outOfStockCount;
  final int activeProductCount;
  final int activeCustomerCount;
  final SavedReceipt? lastReceipt;
  final String? lastReceiptBusinessDate;
  final int? lastReceiptRecordedAt;
  final String? lastReceiptMethod;

  int get inventoryAttentionCount => outOfStockCount + lowStockCount;

  bool get hasOpeningCash => openingCash != null;
  int? get expectedCash =>
      openingCash != null ? openingCash! + cashMovement : null;
  int? get closingVariance => closingCash != null && expectedCash != null
      ? closingCash! - expectedCash!
      : null;
  int get operatingProfit => knownProfit - expensesTotal - inventoryLosses;
  bool get hasMissingCosts => unknownCostSales > 0;
  bool get hasDigitalReceipts => gcashTotal > 0 || mayaTotal > 0;
}

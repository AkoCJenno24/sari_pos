import '../../checkout/application/sale_store.dart';

class DailySummary {
  const DailySummary({
    required this.businessDate,
    this.saleCount = 0,
    this.salesTotal = 0,
    this.knownProfit = 0,
    this.unknownCostSales = 0,
    this.expensesTotal = 0,
    this.cashMovement = 0,
    this.gcashTotal = 0,
    this.mayaTotal = 0,
    this.hasOpeningCash = false,
    this.outstandingUtang = 0,
    this.lowStockCount = 0,
    this.lastReceipt,
  });

  final String businessDate;
  final int saleCount;
  final int salesTotal;
  final int knownProfit;
  final int unknownCostSales;
  final int expensesTotal;
  final int cashMovement;
  final int gcashTotal;
  final int mayaTotal;
  final bool hasOpeningCash;
  final int outstandingUtang;
  final int lowStockCount;
  final SavedReceipt? lastReceipt;

  bool get hasMissingCosts => unknownCostSales > 0;
  bool get hasDigitalReceipts => gcashTotal > 0 || mayaTotal > 0;
}

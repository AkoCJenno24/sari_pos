enum ReportPreset {
  today,
  yesterday,
  last7Days,
  thisWeek,
  thisMonth,
  lastMonth,
  custom,
}

String formatIsoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime parseIsoDate(String iso) {
  final parts = iso.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

class ReportDateRange {
  const ReportDateRange({
    required this.startDate,
    required this.endDate,
    this.preset = ReportPreset.custom,
  });

  /// Inclusive start date (`YYYY-MM-DD`).
  final String startDate;

  /// Inclusive end date (`YYYY-MM-DD`).
  final String endDate;
  final ReportPreset preset;
}

class EffectiveReportRange {
  const EffectiveReportRange({
    required this.requestedStart,
    required this.requestedEnd,
    required this.effectiveStart,
    required this.effectiveEnd,
    required this.isPremium,
    required this.cutoffDate,
    required this.clampedByFreePlan,
    required this.emptyBeforeCutoff,
  });

  final String requestedStart;
  final String requestedEnd;
  final String effectiveStart;
  final String effectiveEnd;
  final bool isPremium;
  final String cutoffDate;
  final bool clampedByFreePlan;
  final bool emptyBeforeCutoff;
}

/// Free reports start on the first day of the previous calendar month
/// and include the current month to date (e.g. Jan 15, 2027 -> Dec 1, 2026).
String freeReportCutoffDate(DateTime today) {
  final prevMonth = DateTime(today.year, today.month - 1, 1);
  return formatIsoDate(prevMonth);
}

ReportDateRange resolvePresetRange(ReportPreset preset, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  return switch (preset) {
    ReportPreset.today => ReportDateRange(
      startDate: formatIsoDate(day),
      endDate: formatIsoDate(day),
      preset: preset,
    ),
    ReportPreset.yesterday => ReportDateRange(
      startDate: formatIsoDate(day.subtract(const Duration(days: 1))),
      endDate: formatIsoDate(day.subtract(const Duration(days: 1))),
      preset: preset,
    ),
    ReportPreset.last7Days => ReportDateRange(
      startDate: formatIsoDate(day.subtract(const Duration(days: 6))),
      endDate: formatIsoDate(day),
      preset: preset,
    ),
    ReportPreset.thisWeek => ReportDateRange(
      startDate: formatIsoDate(day.subtract(Duration(days: day.weekday - 1))),
      endDate: formatIsoDate(day),
      preset: preset,
    ),
    ReportPreset.thisMonth => ReportDateRange(
      startDate: formatIsoDate(DateTime(day.year, day.month, 1)),
      endDate: formatIsoDate(day),
      preset: preset,
    ),
    ReportPreset.lastMonth => ReportDateRange(
      startDate: formatIsoDate(DateTime(day.year, day.month - 1, 1)),
      endDate: formatIsoDate(DateTime(day.year, day.month, 0)),
      preset: preset,
    ),
    ReportPreset.custom => ReportDateRange(
      startDate: formatIsoDate(day),
      endDate: formatIsoDate(day),
      preset: preset,
    ),
  };
}

EffectiveReportRange clampRangeForPlan(
  ReportDateRange requested, {
  required DateTime today,
  required bool isPremium,
}) {
  final start = requested.startDate.compareTo(requested.endDate) <= 0
      ? requested.startDate
      : requested.endDate;
  final end = requested.startDate.compareTo(requested.endDate) <= 0
      ? requested.endDate
      : requested.startDate;
  final cutoff = freeReportCutoffDate(today);
  if (isPremium) {
    return EffectiveReportRange(
      requestedStart: start,
      requestedEnd: end,
      effectiveStart: start,
      effectiveEnd: end,
      isPremium: true,
      cutoffDate: cutoff,
      clampedByFreePlan: false,
      emptyBeforeCutoff: false,
    );
  }
  if (end.compareTo(cutoff) < 0) {
    return EffectiveReportRange(
      requestedStart: start,
      requestedEnd: end,
      effectiveStart: cutoff,
      effectiveEnd: end,
      isPremium: false,
      cutoffDate: cutoff,
      clampedByFreePlan: true,
      emptyBeforeCutoff: true,
    );
  }
  final clamped = start.compareTo(cutoff) < 0;
  return EffectiveReportRange(
    requestedStart: start,
    requestedEnd: end,
    effectiveStart: clamped ? cutoff : start,
    effectiveEnd: end,
    isPremium: false,
    cutoffDate: cutoff,
    clampedByFreePlan: clamped,
    emptyBeforeCutoff: false,
  );
}

class ExpenseCategorySummary {
  const ExpenseCategorySummary({
    required this.category,
    required this.count,
    required this.cashTotal,
    required this.digitalTotal,
    required this.total,
  });

  final String category;
  final int count;
  final int cashTotal;
  final int digitalTotal;
  final int total;
}

class ProductSalesRow {
  const ProductSalesRow({
    required this.productName,
    required this.piecesSold,
    required this.revenue,
  });

  final String productName;
  final int piecesSold;
  final int revenue;
}

class InventoryReportRow {
  const InventoryReportRow({
    required this.productId,
    required this.productName,
    required this.available,
    this.inventoryValue,
    this.movingAverageCost,
    this.lowStockThreshold,
  });

  final String productId;
  final String productName;
  final int available;
  final int? inventoryValue;
  final int? movingAverageCost;
  final int? lowStockThreshold;

  bool get isLowStock =>
      (lowStockThreshold != null && available < lowStockThreshold!) ||
      available < 0;
}

class CustomerBalanceRow {
  const CustomerBalanceRow({required this.nickname, required this.balance});

  final String nickname;
  final int balance;
}

class StoreReport {
  const StoreReport({
    required this.range,
    // 1. Sales & 2. Profit and loss (POS-016)
    required this.saleCount,
    required this.salesTotal,
    required this.knownCogs,
    required this.knownGrossProfit,
    required this.unknownCostSales,
    required this.expensesTotal,
    required this.inventoryLosses,
    // 3. Payment breakdown (POS-017)
    required this.cashSales,
    required this.gcashSales,
    required this.mayaSales,
    required this.newUtangSales,
    required this.cashRepaymentsNet,
    required this.digitalRepaymentsNet,
    // 4. Expenses by category (POS-017)
    required this.expensesByCategory,
    // 5. Utang (POS-018)
    required this.currentTotalUtang,
    required this.customerBalances,
    // 6. Cash movement (POS-018)
    required this.cashPurchases,
    required this.cashExpenses,
    required this.ownerCapitalIn,
    required this.ownerCashWithdrawals,
    required this.withdrawalInKind,
    this.openingCash,
    this.closingCash,
    // 7. Product sales (POS-019)
    required this.productSales,
    // 8. Inventory (POS-019)
    required this.inventory,
  });

  final EffectiveReportRange range;
  final int saleCount;
  final int salesTotal;
  final int knownCogs;
  final int knownGrossProfit;
  final int unknownCostSales;
  final int expensesTotal;
  final int inventoryLosses;

  final int cashSales;
  final int gcashSales;
  final int mayaSales;
  final int newUtangSales;
  final int cashRepaymentsNet;
  final int digitalRepaymentsNet;

  final List<ExpenseCategorySummary> expensesByCategory;

  final int currentTotalUtang;
  final List<CustomerBalanceRow> customerBalances;

  final int cashPurchases;
  final int cashExpenses;
  final int ownerCapitalIn;
  final int ownerCashWithdrawals;
  final int withdrawalInKind;
  final int? openingCash;
  final int? closingCash;

  final List<ProductSalesRow> productSales;
  final List<InventoryReportRow> inventory;

  int get operatingProfit => knownGrossProfit - expensesTotal - inventoryLosses;
  bool get hasMissingCosts => unknownCostSales > 0;
  int get netCashMovement =>
      cashSales +
      cashRepaymentsNet +
      ownerCapitalIn -
      cashPurchases -
      cashExpenses -
      ownerCashWithdrawals;
  int? get expectedCash =>
      openingCash != null ? openingCash! + netCashMovement : null;
  int get totalKnownInventoryValue =>
      inventory.fold<int>(0, (s, r) => s + (r.inventoryValue ?? 0));
  int get lowStockCount => inventory.where((r) => r.isLowStock).length;
}

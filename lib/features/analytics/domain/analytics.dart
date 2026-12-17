import '../../reports/domain/reports.dart';

/// Sort options for product performance analytics.
enum ProductAnalyticsSort { revenue, quantity, profit }

/// One day's aggregated sales and known profit for the Sales Bar Chart.
class SalesTrendPoint {
  const SalesTrendPoint({
    required this.dateKey,
    required this.label,
    required this.salesTotal,
    required this.knownProfit,
    required this.saleCount,
  });

  final String dateKey;
  final String label;
  final int salesTotal;
  final int knownProfit;
  final int saleCount;
}

/// Aggregated sales volume for a specific hour of day (0–23, PHT UTC+8).
class HourlySalesBucket {
  const HourlySalesBucket({
    required this.hour,
    required this.salesTotal,
    required this.saleCount,
  });

  final int hour;
  final int salesTotal;
  final int saleCount;
}

/// Payment method share across Cash, GCash, Maya, and Utang.
class PaymentMixSlice {
  const PaymentMixSlice({
    required this.method,
    required this.total,
    required this.sharePercent,
  });

  /// One of `'cash'`, `'gcash'`, `'maya'`, `'utang'`.
  final String method;
  final int total;

  /// Percentage share `0.0`–`100.0`.
  final double sharePercent;
}

/// Product performance metrics in integer centavos.
class ProductAnalyticsRow {
  const ProductAnalyticsRow({
    required this.productKey,
    this.productId,
    required this.productName,
    this.category,
    required this.piecesSold,
    required this.revenue,
    required this.knownCogs,
    required this.knownProfit,
    required this.unknownCostRevenue,
    this.availableStock,
    this.lowStockThreshold,
  });

  final String productKey;
  final String? productId;
  final String productName;
  final String? category;
  final int piecesSold;
  final int revenue;
  final int knownCogs;
  final int knownProfit;
  final int unknownCostRevenue;
  final int? availableStock;
  final int? lowStockThreshold;

  bool get hasMissingCost => unknownCostRevenue > 0;
  bool get isQuickSale => productId == null;

  /// Known gross margin percentage when all revenue in the row has known cost.
  /// Returns `null` when revenue is zero or any portion has missing cost so we
  /// never invent a misleading margin.
  double? get knownMarginPercent {
    final knownRevenue = revenue - unknownCostRevenue;
    if (knownRevenue <= 0 || unknownCostRevenue > 0) return null;
    return (knownProfit * 100.0) / knownRevenue;
  }

  bool get isLowStock =>
      availableStock != null &&
      ((lowStockThreshold != null && availableStock! <= lowStockThreshold!) ||
          availableStock! < 0);
}

/// Revenue and unit share grouped by product category.
class CategorySalesRow {
  const CategorySalesRow({
    required this.category,
    required this.piecesSold,
    required this.revenue,
    required this.sharePercent,
  });

  final String category;
  final int piecesSold;
  final int revenue;
  final double sharePercent;
}

/// Active product with zero sales during the selected period.
class SlowMoverRow {
  const SlowMoverRow({
    required this.productId,
    required this.productName,
    this.category,
    this.availableStock,
  });

  final String productId;
  final String productName;
  final String? category;
  final int? availableStock;
}

/// Complete offline analytics snapshot for a requested date range.
class StoreAnalytics {
  const StoreAnalytics({
    required this.range,
    required this.saleCount,
    required this.salesTotal,
    required this.knownProfit,
    required this.unknownCostSales,
    required this.previousSaleCount,
    required this.previousSalesTotal,
    required this.previousKnownProfit,
    required this.dailyTrend,
    required this.hourlyBuckets,
    required this.paymentMix,
    required this.productPerformance,
    required this.categoryBreakdown,
    required this.slowMovers,
    required this.restockPriority,
  });

  final EffectiveReportRange range;
  final int saleCount;
  final int salesTotal;
  final int knownProfit;
  final int unknownCostSales;

  final int previousSaleCount;
  final int previousSalesTotal;
  final int previousKnownProfit;

  final List<SalesTrendPoint> dailyTrend;
  final List<HourlySalesBucket> hourlyBuckets;
  final List<PaymentMixSlice> paymentMix;
  final List<ProductAnalyticsRow> productPerformance;
  final List<CategorySalesRow> categoryBreakdown;
  final List<SlowMoverRow> slowMovers;
  final List<ProductAnalyticsRow> restockPriority;

  bool get hasMissingCosts => unknownCostSales > 0;

  int get averageBasketCentavos =>
      saleCount > 0 ? (salesTotal ~/ saleCount) : 0;

  int get previousAverageBasketCentavos =>
      previousSaleCount > 0 ? (previousSalesTotal ~/ previousSaleCount) : 0;

  double? get salesDeltaPercent =>
      percentChange(salesTotal, previousSalesTotal);

  double? get profitDeltaPercent =>
      percentChange(knownProfit, previousKnownProfit);

  double? get saleCountDeltaPercent =>
      percentChange(saleCount, previousSaleCount);

  double? get averageBasketDeltaPercent =>
      percentChange(averageBasketCentavos, previousAverageBasketCentavos);

  HourlySalesBucket? get peakHour {
    HourlySalesBucket? best;
    for (final bucket in hourlyBuckets) {
      if (bucket.salesTotal <= 0) continue;
      if (best == null || bucket.salesTotal > best.salesTotal) {
        best = bucket;
      }
    }
    return best;
  }

  List<ProductAnalyticsRow> sortedProducts(ProductAnalyticsSort sort) {
    final copy = List<ProductAnalyticsRow>.of(productPerformance);
    copy.sort((a, b) {
      final primary = switch (sort) {
        ProductAnalyticsSort.revenue => b.revenue.compareTo(a.revenue),
        ProductAnalyticsSort.quantity => b.piecesSold.compareTo(a.piecesSold),
        ProductAnalyticsSort.profit => b.knownProfit.compareTo(a.knownProfit),
      };
      if (primary != 0) return primary;
      return b.revenue.compareTo(a.revenue);
    });
    return copy;
  }
}

/// Computes the immediately preceding inclusive date range of equal day count.
ReportDateRange previousPeriodRange(EffectiveReportRange current) {
  final start = parseIsoDate(current.effectiveStart);
  final end = parseIsoDate(current.effectiveEnd);
  final daySpan = end.difference(start).inDays + 1;
  final prevEnd = start.subtract(const Duration(days: 1));
  final prevStart = prevEnd.subtract(Duration(days: daySpan - 1));
  return ReportDateRange(
    startDate: formatIsoDate(prevStart),
    endDate: formatIsoDate(prevEnd),
    preset: ReportPreset.custom,
  );
}

/// Returns percentage change `((current - previous) / previous) * 100`, or
/// `null` when [previous] is zero (avoiding division by zero).
double? percentChange(int current, int previous) {
  if (previous <= 0) return null;
  return ((current - previous) * 100.0) / previous;
}

/// Gap-fills daily sales trend points across `[startIso, endIso]` inclusive.
List<SalesTrendPoint> buildContinuousDailyTrend({
  required String startIso,
  required String endIso,
  required Map<String, ({int salesTotal, int knownProfit, int saleCount})>
  byDate,
}) {
  final start = parseIsoDate(startIso);
  final end = parseIsoDate(endIso);
  if (end.isBefore(start)) return const [];
  final points = <SalesTrendPoint>[];
  var cursor = start;
  while (!cursor.isAfter(end)) {
    final key = formatIsoDate(cursor);
    final row = byDate[key];
    points.add(
      SalesTrendPoint(
        dateKey: key,
        label: '${cursor.month}/${cursor.day}',
        salesTotal: row?.salesTotal ?? 0,
        knownProfit: row?.knownProfit ?? 0,
        saleCount: row?.saleCount ?? 0,
      ),
    );
    cursor = cursor.add(const Duration(days: 1));
  }
  return points;
}

/// Builds payment mix slices with percentages summing to 100% when total > 0.
List<PaymentMixSlice> buildPaymentMix({
  required int cash,
  required int gcash,
  required int maya,
  required int utang,
}) {
  final total = cash + gcash + maya + utang;
  final entries = [
    ('cash', cash),
    ('gcash', gcash),
    ('maya', maya),
    ('utang', utang),
  ];
  return [
    for (final (method, amount) in entries)
      if (amount > 0)
        PaymentMixSlice(
          method: method,
          total: amount,
          sharePercent: total > 0 ? (amount * 100.0) / total : 0,
        ),
  ];
}

/// Builds category breakdown from product performance rows.
List<CategorySalesRow> buildCategoryBreakdown(
  List<ProductAnalyticsRow> products, {
  String uncategorizedLabel = 'Uncategorized',
  String quickSaleLabel = 'Quick Sale',
}) {
  final totals = <String, ({int pieces, int revenue})>{};
  var grandRevenue = 0;
  for (final p in products) {
    final key = p.isQuickSale
        ? quickSaleLabel
        : ((p.category?.trim().isNotEmpty ?? false)
              ? p.category!.trim()
              : uncategorizedLabel);
    final prev = totals[key];
    totals[key] = (
      pieces: (prev?.pieces ?? 0) + p.piecesSold,
      revenue: (prev?.revenue ?? 0) + p.revenue,
    );
    grandRevenue += p.revenue;
  }
  final rows = [
    for (final e in totals.entries)
      CategorySalesRow(
        category: e.key,
        piecesSold: e.value.pieces,
        revenue: e.value.revenue,
        sharePercent: grandRevenue > 0
            ? (e.value.revenue * 100.0) / grandRevenue
            : 0,
      ),
  ];
  rows.sort((a, b) => b.revenue.compareTo(a.revenue));
  return rows;
}

/// Formats an hour `0–23` as a compact 12-hour label (e.g. `7 AM`, `12 PM`).
String formatHourLabel(int hour) {
  final h = hour % 24;
  if (h == 0) return '12 AM';
  if (h < 12) return '$h AM';
  if (h == 12) return '12 PM';
  return '${h - 12} PM';
}

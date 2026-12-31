import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../cloud/application/cloud_gateway.dart';
import '../../cloud/domain/plan_entitlements.dart';
import '../../cloud/presentation/subscription_plan_page.dart';
import '../../history/presentation/history_page.dart';
import '../../reports/domain/reports.dart';
import '../../reports/presentation/report_period_selector.dart';
import '../domain/analytics.dart';
import 'analytics_charts.dart';

/// Offline Sales & Product Analytics screen (Premium & 60-day Free Trial).
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage(
    this.workspace, {
    super.key,
    required this.gateway,
    this.clock = DateTime.now,
    this.isPremiumOverride,
  });

  final StoreWorkspace workspace;
  final CloudGateway gateway;
  final DateTime Function() clock;
  final bool? isPremiumOverride;

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  static const List<ReportPreset> _presetOrder = [
    ReportPreset.today,
    ReportPreset.yesterday,
    ReportPreset.thisWeek,
    ReportPreset.thisMonth,
    ReportPreset.last7Days,
    ReportPreset.lastMonth,
    ReportPreset.custom,
  ];

  ReportPreset _preset = ReportPreset.thisWeek;
  late ReportDateRange _range = resolvePresetRange(
    ReportPreset.thisWeek,
    widget.clock(),
  );
  int _tabIndex = 0; // 0 = Sales, 1 = Products
  ProductAnalyticsSort _productSort = ProductAnalyticsSort.revenue;
  bool _showAllSlowMovers = false;

  late Future<({PlanEntitlement? entitlement, StoreAnalytics? analytics})>
  _future = _load();

  Future<({PlanEntitlement? entitlement, StoreAnalytics? analytics})>
  _load() async {
    final ent = await widget.workspace.getPlanEntitlement();
    final hasAccess = widget.isPremiumOverride ?? ent.isPremium;
    if (!hasAccess) {
      return (entitlement: ent, analytics: null);
    }
    final data = await widget.workspace.buildAnalytics(_range, isPremium: true);
    return (entitlement: ent, analytics: data);
  }

  void _selectPreset(ReportPreset preset) {
    setState(() {
      _preset = preset;
      _range = resolvePresetRange(preset, widget.clock());
      _future = _load();
    });
  }

  Future<void> _pickCustomRange() async {
    final now = widget.clock();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: parseIsoDate(_range.startDate),
        end: parseIsoDate(_range.endDate),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _preset = ReportPreset.custom;
      _range = ReportDateRange(
        startDate: formatIsoDate(picked.start),
        endDate: formatIsoDate(picked.end),
        preset: ReportPreset.custom,
      );
      _future = _load();
    });
  }

  Future<void> _openCostCorrections() async {
    final revised = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => CostCorrectionPage(widget.workspace),
      ),
    );
    if (revised == true && mounted) {
      setState(() => _future = _load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Analytics', 'Analytics'),
      maxContentWidth: 640,
      back: () => Navigator.maybePop(context),
      child:
          FutureBuilder<
            ({PlanEntitlement? entitlement, StoreAnalytics? analytics})
          >(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return SariEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: t(
                    'Cannot load analytics',
                    'Hindi mabuksan ang analytics',
                  ),
                  subtitle: t(
                    'Check device storage and retry.',
                    'Tingnan ang espasyo at subukang muli.',
                  ),
                  actionLabel: t('Retry', 'Subukang muli'),
                  onAction: () => setState(() => _future = _load()),
                );
              }
              if (snapshot.connectionState != ConnectionState.done ||
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data!;
              if (data.analytics == null) {
                return _buildPremiumGate(context, data.entitlement);
              }
              return _buildContent(context, data.analytics!);
            },
          ),
    );
  }

  Widget _buildPremiumGate(BuildContext context, PlanEntitlement? ent) {
    final t = Language.of(context);
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 96),
      children: [
        Container(
          key: const ValueKey('analytics-premium-gate'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: corners,
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: c.badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.workspace_premium_outlined,
                      size: 14,
                      color: c.badgeFg,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      t('PREMIUM FEATURE', 'PARA SA PREMIUM'),
                      style: TextStyle(
                        color: c.badgeFg,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                t('Sales & Product Analytics', 'Analytics ng Benta at Paninda'),
                style: context.strongStyle.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 6),
              Text(
                t(
                  'Included with Sari POS Premium and your 60-day Free Trial. Upgrade to unlock visual insights for your store:',
                  'Kasama ito sa Sari POS Premium at 60-araw na Libreng Trial. Mag-upgrade para makita ang:',
                ),
                style: TextStyle(color: c.textSecondary, height: 1.3),
              ),
              const SizedBox(height: 8),
              _FeatureBullet(
                t(
                  'Daily sales bar charts with period-over-period comparisons',
                  'Bar chart ng benta bawat araw at paghahambing ng panahon',
                ),
              ),
              _FeatureBullet(
                t(
                  'Peak selling hours & payment mix (Cash, GCash, Maya, Utang)',
                  'Pinakamalakas na oras ng benta at hati ng bayad',
                ),
              ),
              _FeatureBullet(
                t(
                  'Top-selling products by revenue, quantity, and profit',
                  'Pinakamabentang paninda ayon sa benta, dami, at tubo',
                ),
              ),
              _FeatureBullet(
                t(
                  'Slow-moving items & restock priority alerts',
                  'Matumal na paninda at listahan ng kailangang i-restock',
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                key: const ValueKey('analytics-upgrade-button'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => SubscriptionPlanPage(
                        widget.workspace,
                        gateway: widget.gateway,
                      ),
                    ),
                  );
                  if (mounted) setState(() => _future = _load());
                },
                icon: const Icon(Icons.workspace_premium_outlined),
                label: Text(
                  ent?.status == PlanStatus.setupIncomplete
                      ? t(
                          'Start 60-Day Free Trial',
                          'Simulan ang 60-Araw Trial',
                        )
                      : t('View Subscription & Plan', 'Tingnan ang Plano'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, StoreAnalytics a) {
    final t = Language.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportPeriodSelector(
          keyPrefix: 'analytics-preset',
          presets: _presetOrder,
          selectedPreset: _preset,
          effectiveStart: a.range.effectiveStart,
          effectiveEnd: a.range.effectiveEnd,
          onSelectPreset: _selectPreset,
          onPickCustom: _pickCustomRange,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _TabButton(
                key: const ValueKey('analytics-tab-sales'),
                label: t('Sales', 'Benta'),
                icon: Icons.bar_chart_rounded,
                selected: _tabIndex == 0,
                onTap: () => setState(() => _tabIndex = 0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TabButton(
                key: const ValueKey('analytics-tab-products'),
                label: t('Products', 'Paninda'),
                icon: Icons.inventory_2_outlined,
                selected: _tabIndex == 1,
                onTap: () => setState(() => _tabIndex = 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              final next = _load();
              setState(() {
                _future = next;
              });
              await next.then<void>((_) {}).catchError((_) {});
            },
            child: _tabIndex == 0
                ? _buildSalesTab(context, a)
                : _buildProductsTab(context, a),
          ),
        ),
      ],
    );
  }

  Widget _buildSalesTab(BuildContext context, StoreAnalytics a) {
    final t = Language.of(context);
    final c = context.colors;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 72),
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _KpiTile(
                  key: const ValueKey('analytics-kpi-sales'),
                  label: t('Total sales', 'Kabuuang benta'),
                  value: pesos(a.salesTotal),
                  icon: Icons.payments_outlined,
                  iconColor: c.primary,
                  iconBg: c.primarySoft,
                  deltaPercent: a.salesDeltaPercent,
                  subtitle: t('vs prior period', 'kumpara sa dati'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiTile(
                  key: const ValueKey('analytics-kpi-profit'),
                  label: t('Known profit', 'Tubo'),
                  value: pesos(a.knownProfit),
                  icon: Icons.trending_up_rounded,
                  iconColor: c.primary,
                  iconBg: c.primarySoft,
                  deltaPercent: a.profitDeltaPercent,
                  subtitle: a.hasMissingCosts
                      ? t(
                          '${pesos(a.unknownCostSales)} missing cost',
                          '${pesos(a.unknownCostSales)} walang puhunan',
                        )
                      : t('vs prior period', 'kumpara sa dati'),
                  subtitleColor: a.hasMissingCosts ? c.warning : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _KpiTile(
                  key: const ValueKey('analytics-kpi-count'),
                  label: t('Transactions', 'Mga benta'),
                  value: '${a.saleCount}',
                  icon: Icons.receipt_long_outlined,
                  iconColor: c.info,
                  iconBg: c.infoSoft,
                  deltaPercent: a.saleCountDeltaPercent,
                  subtitle: t('Completed sales', 'Natapos na benta'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiTile(
                  key: const ValueKey('analytics-kpi-basket'),
                  label: t('Avg. basket', 'Karaniwang benta'),
                  value: pesos(a.averageBasketCentavos),
                  icon: Icons.shopping_basket_outlined,
                  iconColor: c.warning,
                  iconBg: c.warningSoft,
                  deltaPercent: a.averageBasketDeltaPercent,
                  subtitle: t('Per transaction', 'Bawat benta'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final bestDay = a.dailyTrend.isEmpty
                ? null
                : a.dailyTrend.reduce(
                    (curr, next) =>
                        next.salesTotal > curr.salesTotal ? next : curr,
                  );
            return _AnalyticsCard(
              key: const ValueKey('analytics-sales-bar-card'),
              title: t('Daily sales trend', 'Benta bawat araw'),
              subtitle: bestDay != null && bestDay.salesTotal > 0
                  ? t(
                      'Best day: ${bestDay.label} (${pesos(bestDay.salesTotal)}) · Tap any bar',
                      'Pinakamataas: ${bestDay.label} (${pesos(bestDay.salesTotal)})',
                    )
                  : t(
                      'Tap any bar for details',
                      'Pindutin ang bar para sa detalye',
                    ),
              child: SalesBarChart(points: a.dailyTrend),
            );
          },
        ),
        const SizedBox(height: 12),
        _AnalyticsCard(
          key: const ValueKey('analytics-payment-mix-card'),
          title: t('Payment mix', 'Paraan ng bayad'),
          subtitle: t(
            'Reconciled total: ${pesos(a.salesTotal)}',
            'Kabuuang benta: ${pesos(a.salesTotal)}',
          ),
          child: PaymentMixBar(slices: a.paymentMix),
        ),
        const SizedBox(height: 12),
        _AnalyticsCard(
          key: const ValueKey('analytics-peak-hours-card'),
          title: t('Peak selling hours', 'Pinakamalakas na oras'),
          subtitle: a.peakHour != null
              ? t(
                  'Busiest around ${formatHourLabel(a.peakHour!.hour)}',
                  'Pinakamabenta bandang ${formatHourLabel(a.peakHour!.hour)}',
                )
              : null,
          child: PeakHoursBarChart(buckets: a.hourlyBuckets),
        ),
        if (a.hasMissingCosts) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.warningSoft,
              borderRadius: corners,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    '${pesos(a.unknownCostSales)} of sales have missing costs. Add costs to improve known profit accuracy.',
                    'May ${pesos(a.unknownCostSales)} na benta na walang puhunan. Magdagdag ng puhunan para mas tumpak ang tubo.',
                  ),
                  style: TextStyle(
                    color: c.warning,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  key: const ValueKey('analytics-fix-costs-button'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: c.warning,
                  ),
                  onPressed: _openCostCorrections,
                  icon: const Icon(Icons.edit_note, size: 16),
                  label: Text(t('Fix missing costs', 'Ayusin ang puhunan')),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProductsTab(BuildContext context, StoreAnalytics a) {
    final t = Language.of(context);
    final c = context.colors;
    final sorted = a.sortedProducts(_productSort);
    final topRevenue = sorted.isEmpty
        ? 0
        : sorted.fold<int>(0, (m, r) => r.revenue > m ? r.revenue : m);
    final topQty = sorted.isEmpty
        ? 0
        : sorted.fold<int>(0, (m, r) => r.piecesSold > m ? r.piecesSold : m);
    final topProfit = sorted.isEmpty
        ? 0
        : sorted.fold<int>(0, (m, r) => r.knownProfit > m ? r.knownProfit : m);

    final visibleSlowMovers = _showAllSlowMovers
        ? a.slowMovers
        : a.slowMovers.take(5).toList();

    final totalUnitsSold = sorted.fold<int>(0, (s, r) => s + r.piecesSold);
    final totalCategoryRevenue = a.categoryBreakdown.fold<int>(
      0,
      (s, c) => s + c.revenue,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 72),
      children: [
        _AnalyticsCard(
          key: const ValueKey('analytics-top-sellers-card'),
          title: t('Top sellers', 'Pinakamabenta'),
          subtitle: sorted.isEmpty
              ? null
              : t(
                  '${sorted.length} products · $totalUnitsSold pcs sold',
                  '${sorted.length} paninda · $totalUnitsSold piraso nabenta',
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                children: [
                  ChoiceChip(
                    key: const ValueKey('sort-revenue'),
                    label: Text(t('Revenue', 'Benta')),
                    selected: _productSort == ProductAnalyticsSort.revenue,
                    onSelected: (_) => setState(
                      () => _productSort = ProductAnalyticsSort.revenue,
                    ),
                  ),
                  ChoiceChip(
                    key: const ValueKey('sort-quantity'),
                    label: Text(t('Qty sold', 'Dami')),
                    selected: _productSort == ProductAnalyticsSort.quantity,
                    onSelected: (_) => setState(
                      () => _productSort = ProductAnalyticsSort.quantity,
                    ),
                  ),
                  ChoiceChip(
                    key: const ValueKey('sort-profit'),
                    label: Text(t('Profit', 'Tubo')),
                    selected: _productSort == ProductAnalyticsSort.profit,
                    onSelected: (_) => setState(
                      () => _productSort = ProductAnalyticsSort.profit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (sorted.isEmpty)
                Text(
                  t(
                    'No product sales in this period.',
                    'Walang nabentang paninda sa panahong ito.',
                  ),
                  style: TextStyle(color: c.textSecondary),
                )
              else
                for (var i = 0; i < sorted.length; i++) ...[
                  if (i > 0) const Divider(height: 16),
                  _ProductRankRow(
                    rank: i + 1,
                    row: sorted[i],
                    sort: _productSort,
                    maxValue: switch (_productSort) {
                      ProductAnalyticsSort.revenue => topRevenue,
                      ProductAnalyticsSort.quantity => topQty,
                      ProductAnalyticsSort.profit => topProfit,
                    },
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _AnalyticsCard(
          key: const ValueKey('analytics-category-card'),
          title: t('Sales by category', 'Benta ayon sa kategorya'),
          subtitle: a.categoryBreakdown.isEmpty
              ? null
              : t(
                  '${a.categoryBreakdown.length} categories · ${pesos(totalCategoryRevenue)}',
                  '${a.categoryBreakdown.length} kategorya · ${pesos(totalCategoryRevenue)}',
                ),
          child: a.categoryBreakdown.isEmpty
              ? Text(
                  t('No category data yet.', 'Wala pang datos ng kategorya.'),
                  style: TextStyle(color: c.textSecondary),
                )
              : Column(
                  children: [
                    for (final cat in a.categoryBreakdown) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cat.category,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${cat.sharePercent.toStringAsFixed(0)}% · ${pesos(cat.revenue)}',
                                  style: TextStyle(
                                    color: c.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (cat.sharePercent / 100.0).clamp(
                                  0.0,
                                  1.0,
                                ),
                                minHeight: 7,
                                backgroundColor: c.elevatedSurface,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  c.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 12),
        _AnalyticsCard(
          key: const ValueKey('analytics-restock-card'),
          title: t('Restock priority', 'Kailangang i-restock'),
          subtitle: t(
            'Low-stock tracked items ranked by recent sales',
            'Mababang stock na mabenta',
          ),
          child: a.restockPriority.isEmpty
              ? Text(
                  t(
                    'All tracked items are above low-stock levels.',
                    'Sapat ang stock ng lahat ng paninda.',
                  ),
                  style: TextStyle(color: c.textSecondary),
                )
              : Column(
                  children: [
                    for (final item in a.restockPriority)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    t(
                                      '${item.piecesSold} sold in period',
                                      '${item.piecesSold} nabenta',
                                    ),
                                    style: TextStyle(
                                      color: c.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: (item.availableStock ?? 0) <= 0
                                    ? c.dangerSoft
                                    : c.warningSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                (item.availableStock ?? 0) <= 0
                                    ? t(
                                        'Out (${item.availableStock ?? 0})',
                                        'Ubos (${item.availableStock ?? 0})',
                                      )
                                    : t(
                                        '${item.availableStock ?? 0} left',
                                        '${item.availableStock ?? 0} natira',
                                      ),
                                style: TextStyle(
                                  color: (item.availableStock ?? 0) <= 0
                                      ? c.danger
                                      : c.warning,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        _AnalyticsCard(
          key: const ValueKey('analytics-slow-movers-card'),
          title: t('Slow movers (0 sales)', 'Matumal (0 benta)'),
          subtitle: t(
            'Active products with no sales in this period',
            'Mga panindang walang benta sa panahong ito',
          ),
          child: a.slowMovers.isEmpty
              ? Text(
                  t(
                    'Every active product had at least one sale!',
                    'Lahat ng aktibong paninda ay may benta!',
                  ),
                  style: TextStyle(color: c.textSecondary),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final s in visibleSlowMovers)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.productName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (s.availableStock != null)
                              Text(
                                t(
                                  '${s.availableStock} in stock',
                                  '${s.availableStock} stock',
                                ),
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (a.slowMovers.length > 5) ...[
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: () => setState(
                          () => _showAllSlowMovers = !_showAllSlowMovers,
                        ),
                        child: Text(
                          _showAllSlowMovers
                              ? t('Show less', 'Mas kaunti')
                              : t(
                                  'Show all (${a.slowMovers.length})',
                                  'Tingnan lahat (${a.slowMovers.length})',
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: selected ? c.primary : c.surface,
      borderRadius: corners,
      child: InkWell(
        onTap: onTap,
        borderRadius: corners,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: corners,
            border: Border.all(color: selected ? c.primary : c.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? c.onPrimary : c.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? c.onPrimary : c.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.subtitle,
    this.subtitleColor,
    this.deltaPercent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String subtitle;
  final Color? subtitleColor;
  final double? deltaPercent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = deltaPercent;
    final isPositive = d != null && d >= 0;
    final deltaColor = isPositive ? c.success : c.danger;
    final deltaBg = isPositive ? c.successSoft : c.dangerSoft;

    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: corners,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(
              value,
              style: context.strongStyle.copyWith(fontSize: 21),
            ),
          ),
          const SizedBox(height: 4),
          if (d != null)
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: deltaBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${isPositive ? '↑' : '↓'} ${d.abs().toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: deltaColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subtitleColor ?? c.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            )
          else
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: subtitleColor ?? c.textSecondary,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: corners,
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.strongStyle.copyWith(fontSize: 16)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ProductRankRow extends StatelessWidget {
  const _ProductRankRow({
    required this.rank,
    required this.row,
    required this.sort,
    required this.maxValue,
  });

  final int rank;
  final ProductAnalyticsRow row;
  final ProductAnalyticsSort sort;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final metricValue = switch (sort) {
      ProductAnalyticsSort.revenue => row.revenue,
      ProductAnalyticsSort.quantity => row.piecesSold,
      ProductAnalyticsSort.profit => row.knownProfit,
    };
    final fraction = maxValue > 0
        ? (metricValue / maxValue).clamp(0.0, 1.0)
        : 0.0;
    final margin = row.knownMarginPercent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: rank <= 3 ? c.primarySoft : c.elevatedSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: rank <= 3 ? c.primaryStrong : c.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                row.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            Text(
              switch (sort) {
                ProductAnalyticsSort.revenue => pesos(row.revenue),
                ProductAnalyticsSort.quantity => '${row.piecesSold} pcs',
                ProductAnalyticsSort.profit => pesos(row.knownProfit),
              },
              style: TextStyle(
                color: c.primaryStrong,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: c.elevatedSurface,
            valueColor: AlwaysStoppedAnimation<Color>(c.primary),
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 2,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(
              '${row.piecesSold} ${t('pcs', 'piraso')} · ${pesos(row.revenue)}',
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
            if (row.hasMissingCost)
              Text(
                t('Missing cost', 'Walang puhunan'),
                style: TextStyle(
                  color: c.warning,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              )
            else if (margin != null)
              Text(
                '${t('Profit', 'Tubo')} ${pesos(row.knownProfit)} (${margin.toStringAsFixed(0)}%)',
                style: TextStyle(
                  color: c.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  const _FeatureBullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, size: 18, color: c.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
        ],
      ),
    );
  }
}

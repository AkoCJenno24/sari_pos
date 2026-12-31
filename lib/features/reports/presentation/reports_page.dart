import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../history/presentation/history_page.dart';
import '../application/report_exporter.dart';
import '../domain/reports.dart';
import 'report_period_selector.dart';

enum ReportSection {
  all,
  profitLoss,
  payments,
  expenses,
  utang,
  cash,
  products,
  inventory,
}

class ReportsPage extends StatefulWidget {
  const ReportsPage(
    this.workspace, {
    super.key,
    this.exporter = const OfflineReportExporter(),
    this.clock = DateTime.now,
    this.isPremium = false,
    this.initialSection = ReportSection.all,
  });

  final StoreWorkspace workspace;
  final ReportExporter exporter;
  final DateTime Function() clock;
  final bool isPremium;
  final ReportSection initialSection;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportPreset _preset = ReportPreset.today;
  late ReportSection _section = widget.initialSection;
  late ReportDateRange _range = resolvePresetRange(
    ReportPreset.today,
    widget.clock(),
  );
  late Future<StoreReport> _reportFuture = _load();
  bool _exporting = false;

  String _sectionLabel(Language t, ReportSection s) => switch (s) {
    ReportSection.all => t('All (8)', 'Lahat (8)'),
    ReportSection.profitLoss => t('Profit & Loss', 'Benta & Tubo'),
    ReportSection.payments => t('Payments', 'Bayad'),
    ReportSection.expenses => t('Expenses', 'Gastos'),
    ReportSection.utang => t('Utang', 'Utang'),
    ReportSection.cash => t('Cash', 'Cash'),
    ReportSection.products => t('Products', 'Paninda'),
    ReportSection.inventory => t('Inventory', 'Stock'),
  };

  bool _showSection(ReportSection target) =>
      _section == ReportSection.all || _section == target;

  Future<void> _openCostCorrections() async {
    final revised = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => CostCorrectionPage(widget.workspace),
      ),
    );
    if (revised == true && mounted) {
      setState(() => _reportFuture = _load());
    }
  }

  Future<StoreReport> _load() async {
    var premium = widget.isPremium;
    if (!premium) {
      final ent = await widget.workspace.getPlanEntitlement();
      premium = ent.isPremium;
    }
    return widget.workspace.buildReport(_range, isPremium: premium);
  }

  void _selectPreset(ReportPreset preset) {
    setState(() {
      _preset = preset;
      _range = resolvePresetRange(preset, widget.clock());
      _reportFuture = _load();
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
      _reportFuture = _load();
    });
  }

  Future<void> _export(StoreReport report, ExportFormat format) async {
    if (_exporting) return;
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final result = await widget.exporter.exportReport(report, format);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result.shared
                ? t(
                    'Shared ${result.fileName} (${result.bytes.length} bytes)',
                    'Naibahagi ang ${result.fileName} (${result.bytes.length} bytes)',
                  )
                : t(
                    'Exported ${result.fileName} (${result.bytes.length} bytes)',
                    'Na-export ang ${result.fileName} (${result.bytes.length} bytes)',
                  ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Could not export report offline. Retry.',
              'Hindi na-export ang ulat. Subukang muli.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Reports', 'Mga ulat'),
      showBottomNav: false,
      maxContentWidth: 640,
      back: () => Navigator.maybePop(context),
      child: FutureBuilder<StoreReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return SariEmptyState(
              icon: Icons.error_outline_rounded,
              title: t(
                'Could not load reports. Check storage and retry.',
                'Hindi mabuksan ang mga ulat. Subukang muli.',
              ),
              actionLabel: t('Retry', 'Subukang muli'),
              onAction: () => setState(() => _reportFuture = _load()),
            );
          }
          if (snapshot.connectionState != ConnectionState.done ||
              !snapshot.hasData) {
            return const SariLoadingView();
          }
          final r = snapshot.data!;
          final c = context.colors;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReportPeriodSelector(
                keyPrefix: 'preset',
                presets: ReportPreset.values,
                selectedPreset: _preset,
                effectiveStart: r.range.effectiveStart,
                effectiveEnd: r.range.effectiveEnd,
                onSelectPreset: _selectPreset,
                onPickCustom: _pickCustomRange,
                clampedCutoffDate: r.range.clampedByFreePlan
                    ? r.range.cutoffDate
                    : null,
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final s in ReportSection.values) ...[
                      ChoiceChip(
                        key: ValueKey('report-section-${s.name}'),
                        visualDensity: VisualDensity.compact,
                        label: Text(_sectionLabel(t, s)),
                        selected: _section == s,
                        onSelected: (_) => setState(() => _section = s),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              gap,
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    final next = _load();
                    setState(() {
                      _reportFuture = next;
                    });
                    await next.then<void>((_) {}).catchError((_) {});
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 56),
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_showSection(ReportSection.profitLoss)) ...[
                            _ReportCard(
                              title: t(
                                '1. Sales & 2. Profit and Loss',
                                '1. Benta at 2. Tubo',
                              ),
                              children: [
                                _RowLine(
                                  t('Transactions', 'Bilang ng benta'),
                                  '${r.saleCount}',
                                ),
                                _RowLine(
                                  t('Gross sales', 'Kabuuang benta'),
                                  pesos(r.salesTotal),
                                ),
                                _RowLine(
                                  t('Known COGS', 'Puhunan'),
                                  pesos(r.knownCogs),
                                ),
                                _RowLine(
                                  t('Known gross profit', 'Gross profit'),
                                  pesos(r.knownGrossProfit),
                                  bold: true,
                                ),
                                if (r.hasMissingCosts)
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: c.warningSoft,
                                      borderRadius: innerCorners,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t(
                                            'Warning: ${pesos(r.unknownCostSales)} of sales are missing costs.',
                                            'Babala: ${pesos(r.unknownCostSales)} ng benta ay walang puhunan.',
                                          ),
                                          key: const ValueKey(
                                            'report-missing-cost-warning',
                                          ),
                                          style: TextStyle(
                                            color: c.warning,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          t(
                                            'Historical cost corrections update known profit for the original sale period.',
                                            'Ina-update ng pagtatama ng puhunan ang alam na tubo sa orihinal na petsa ng benta.',
                                          ),
                                          style: TextStyle(
                                            color: c.textSecondary,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        OutlinedButton.icon(
                                          key: const ValueKey(
                                            'report-fix-costs-button',
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                            foregroundColor: c.warning,
                                          ),
                                          onPressed: _openCostCorrections,
                                          icon: const Icon(
                                            Icons.edit_note,
                                            size: 16,
                                          ),
                                          label: Text(
                                            t(
                                              'Fix missing costs',
                                              'Ayusin ang puhunan',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                _RowLine(
                                  t('Operating expenses', 'Mga gastos'),
                                  pesos(r.expensesTotal),
                                ),
                                _RowLine(
                                  t('Inventory losses', 'Lugi sa stock'),
                                  pesos(r.inventoryLosses),
                                ),
                                if (r.inventoryLosses > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 2,
                                      bottom: 4,
                                    ),
                                    child: Text(
                                      t(
                                        'Expired, damaged, or missing stock reduces operating profit without changing cash or sales.',
                                        'Binabawasan ng paso, sira, o nawawalang stock ang netong tubo nang walang bawas sa cash o benta.',
                                      ),
                                      style: TextStyle(
                                        color: c.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                const Divider(),
                                _RowLine(
                                  t('Operating profit', 'Netong tubo'),
                                  pesos(r.operatingProfit),
                                  bold: true,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  t(
                                    'Known gross profit covers only sales with known costs. Operating profit = Known gross profit − Operating expenses − Inventory losses.',
                                    'Saklaw lang ng gross profit ang bentang may alam na puhunan. Netong tubo = Gross profit − Mga gastos − Lugi sa stock.',
                                  ),
                                  key: const ValueKey(
                                    'report-profit-explanation',
                                  ),
                                  style: TextStyle(
                                    color: c.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            gap,
                          ],
                          if (_showSection(ReportSection.payments)) ...[
                            _ReportCard(
                              title: t(
                                '3. Payment Breakdown',
                                '3. Paraan ng Bayad',
                              ),
                              children: [
                                _RowLine('Cash', pesos(r.cashSales)),
                                _RowLine('GCash', pesos(r.gcashSales)),
                                _RowLine('Maya', pesos(r.mayaSales)),
                                _RowLine(
                                  t('New Utang', 'Bagong Utang'),
                                  pesos(r.newUtangSales),
                                ),
                                const Divider(),
                                _RowLine(
                                  t(
                                    'Utang collections (Cash)',
                                    'Bayad utang (Cash)',
                                  ),
                                  pesos(r.cashRepaymentsNet),
                                ),
                                _RowLine(
                                  t(
                                    'Utang collections (Digital)',
                                    'Bayad utang (Digital)',
                                  ),
                                  pesos(r.digitalRepaymentsNet),
                                ),
                              ],
                            ),
                            gap,
                          ],
                          if (_showSection(ReportSection.expenses)) ...[
                            _ReportCard(
                              title: t(
                                '4. Expenses by Category',
                                '4. Gastos bawat Kategorya',
                              ),
                              children: [
                                if (r.expensesByCategory.isEmpty)
                                  Text(
                                    t(
                                      'No expenses in this period.',
                                      'Walang gastos.',
                                    ),
                                  )
                                else
                                  for (final cat in r.expensesByCategory)
                                    _RowLine(
                                      '${cat.category} (${cat.count})',
                                      pesos(cat.total),
                                    ),
                              ],
                            ),
                            gap,
                          ],
                          if (_showSection(ReportSection.utang)) ...[
                            _ReportCard(
                              title: t('5. Utang Summary', '5. Buod ng Utang'),
                              children: [
                                _RowLine(
                                  t('Total outstanding', 'Kabuuang utang'),
                                  pesos(r.currentTotalUtang),
                                  bold: true,
                                ),
                                for (final cust in r.customerBalances)
                                  _RowLine(cust.nickname, pesos(cust.balance)),
                              ],
                            ),
                            gap,
                          ],
                          if (_showSection(ReportSection.cash)) ...[
                            _ReportCard(
                              title: t('6. Cash Movement', '6. Galaw ng Cash'),
                              children: [
                                _RowLine(
                                  t('Cash sales', 'Cash na benta'),
                                  pesos(r.cashSales),
                                ),
                                _RowLine(
                                  t('Cash repayments', 'Bayad utang (Cash)'),
                                  pesos(r.cashRepaymentsNet),
                                ),
                                _RowLine(
                                  t('Owner capital added', 'Dagdag puhunan'),
                                  pesos(r.ownerCapitalIn),
                                ),
                                _RowLine(
                                  t('Cash purchases', 'Cash na bili ng stock'),
                                  pesos(-r.cashPurchases),
                                ),
                                _RowLine(
                                  t('Cash expenses', 'Cash na gastos'),
                                  pesos(-r.cashExpenses),
                                ),
                                _RowLine(
                                  t(
                                    'Owner cash withdrawals',
                                    'Kinuha ng may-ari',
                                  ),
                                  pesos(-r.ownerCashWithdrawals),
                                ),
                                const Divider(),
                                _RowLine(
                                  t('Net cash movement', 'Kabuuang galaw'),
                                  signedPesos(r.netCashMovement),
                                  bold: true,
                                ),
                                if (r.openingCash != null) ...[
                                  _RowLine(
                                    t('Opening cash', 'Panukli'),
                                    pesos(r.openingCash!),
                                  ),
                                  _RowLine(
                                    t(
                                      'Expected drawer cash',
                                      'Inaasahang cash',
                                    ),
                                    pesos(r.expectedCash!),
                                    bold: true,
                                  ),
                                ],
                              ],
                            ),
                            gap,
                          ],
                          if (_showSection(ReportSection.products)) ...[
                            _ReportCard(
                              title: t(
                                '7. Product Sales',
                                '7. Benta ng Paninda',
                              ),
                              children: [
                                if (r.productSales.isEmpty)
                                  Text(
                                    t(
                                      'No product sales in this period.',
                                      'Walang benta.',
                                    ),
                                  )
                                else
                                  for (final p in r.productSales)
                                    _RowLine(
                                      '${p.productName} (${p.piecesSold} pcs)',
                                      pesos(p.revenue),
                                    ),
                              ],
                            ),
                            gap,
                          ],
                          if (_showSection(ReportSection.inventory))
                            _ReportCard(
                              title: t('8. Inventory', '8. Imbentaryo'),
                              children: [
                                _RowLine(
                                  t('Known inventory value', 'Alam na halaga'),
                                  pesos(r.totalKnownInventoryValue),
                                  bold: true,
                                ),
                                _RowLine(
                                  t('Low-stock alerts', 'Mababang stock'),
                                  '${r.lowStockCount}',
                                ),
                                for (final inv in r.inventory)
                                  _RowLine(
                                    '${inv.productName}${inv.available <= 0 ? ' (OUT)' : (inv.isLowStock ? ' (LOW)' : '')}',
                                    '${inv.available} pcs',
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              gap,
              SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('export-csv-button'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _exporting
                            ? null
                            : () => _export(r, ExportFormat.csv),
                        icon: const Icon(Icons.table_chart_outlined, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            t('Export CSV', 'I-export CSV'),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('export-pdf-button'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: _exporting
                            ? null
                            : () => _export(r, ExportFormat.pdf),
                        icon: const Icon(
                          Icons.picture_as_pdf_outlined,
                          size: 18,
                        ),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            t('Export PDF', 'I-export PDF'),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.strongStyle.copyWith(color: c.primaryStrong),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label, style: bold ? strong : null)),
        Text(value, style: bold ? strong : null),
      ],
    ),
  );
}

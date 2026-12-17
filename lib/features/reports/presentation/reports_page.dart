import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../application/report_exporter.dart';
import '../domain/reports.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage(
    this.workspace, {
    super.key,
    this.exporter = const OfflineReportExporter(),
    this.clock = DateTime.now,
    this.isPremium = false,
  });

  final StoreWorkspace workspace;
  final ReportExporter exporter;
  final DateTime Function() clock;
  final bool isPremium;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportPreset _preset = ReportPreset.today;
  late ReportDateRange _range = resolvePresetRange(
    ReportPreset.today,
    widget.clock(),
  );
  late Future<StoreReport> _reportFuture = _load();
  bool _exporting = false;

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

  String _presetLabel(Language t, ReportPreset p) => switch (p) {
    ReportPreset.today => t('Today', 'Ngayon'),
    ReportPreset.yesterday => t('Yesterday', 'Kahapon'),
    ReportPreset.last7Days => t('Last 7 days', '7 araw'),
    ReportPreset.thisWeek => t('This week', 'Linggong ito'),
    ReportPreset.thisMonth => t('This month', 'Buwang ito'),
    ReportPreset.lastMonth => t('Last month', 'Nakaraang buwan'),
    ReportPreset.custom => t('Custom', 'Custom'),
  };

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Reports', 'Mga ulat'),
      back: () => Navigator.maybePop(context),
      child: FutureBuilder<StoreReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: FilledButton(
                onPressed: () => setState(() => _reportFuture = _load()),
                child: Text(t('Retry', 'Subukang muli')),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done ||
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final r = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final p in ReportPreset.values) ...[
                      ChoiceChip(
                        key: ValueKey('preset-${p.name}'),
                        label: Text(_presetLabel(t, p)),
                        selected: _preset == p,
                        onSelected: (_) => p == ReportPreset.custom
                            ? _pickCustomRange()
                            : _selectPreset(p),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${r.range.effectiveStart} → ${r.range.effectiveEnd}',
                style: TextStyle(
                  color: context.colors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (r.range.clampedByFreePlan) ...[
                const SizedBox(height: 4),
                Container(
                  key: const ValueKey('free-cutoff-banner'),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.colors.warningSoft,
                    borderRadius: corners,
                  ),
                  child: Text(
                    t(
                      'Free plan reports include ${r.range.cutoffDate} onwards.',
                      'Hanggang ${r.range.cutoffDate} pataas lang sa free plan.',
                    ),
                    style: TextStyle(
                      color: context.colors.warning,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
              gap,
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 56),
                  children: [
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
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              t(
                                'Warning: ${pesos(r.unknownCostSales)} of sales are missing costs.',
                                'Babala: ${pesos(r.unknownCostSales)} ng benta ay walang puhunan.',
                              ),
                              key: const ValueKey(
                                'report-missing-cost-warning',
                              ),
                              style: TextStyle(
                                color: context.colors.warning,
                                fontWeight: FontWeight.bold,
                              ),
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
                        const Divider(),
                        _RowLine(
                          t('Operating profit', 'Netong tubo'),
                          pesos(r.operatingProfit),
                          bold: true,
                        ),
                      ],
                    ),
                    gap,
                    _ReportCard(
                      title: t('3. Payment Breakdown', '3. Paraan ng Bayad'),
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
                          t('Utang collections (Cash)', 'Bayad utang (Cash)'),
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
                    _ReportCard(
                      title: t(
                        '4. Expenses by Category',
                        '4. Gastos bawat Kategorya',
                      ),
                      children: [
                        if (r.expensesByCategory.isEmpty)
                          Text(
                            t('No expenses in this period.', 'Walang gastos.'),
                          )
                        else
                          for (final c in r.expensesByCategory)
                            _RowLine(
                              '${c.category} (${c.count})',
                              pesos(c.total),
                            ),
                      ],
                    ),
                    gap,
                    _ReportCard(
                      title: t('5. Utang Summary', '5. Buod ng Utang'),
                      children: [
                        _RowLine(
                          t('Total outstanding', 'Kabuuang utang'),
                          pesos(r.currentTotalUtang),
                          bold: true,
                        ),
                        for (final c in r.customerBalances)
                          _RowLine(c.nickname, pesos(c.balance)),
                      ],
                    ),
                    gap,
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
                          t('Owner cash withdrawals', 'Kinuha ng may-ari'),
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
                            t('Expected drawer cash', 'Inaasahang cash'),
                            pesos(r.expectedCash!),
                            bold: true,
                          ),
                        ],
                      ],
                    ),
                    gap,
                    _ReportCard(
                      title: t('7. Product Sales', '7. Benta ng Paninda'),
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
                    _ReportCard(
                      title: t('8. Inventory', '8. Imbentaryo'),
                      children: [
                        _RowLine(
                          t('Known inventory value', 'Halaga ng stock'),
                          pesos(r.totalKnownInventoryValue),
                          bold: true,
                        ),
                        _RowLine(
                          t('Low-stock alerts', 'Mababang stock'),
                          '${r.lowStockCount}',
                        ),
                        for (final inv in r.inventory)
                          _RowLine(
                            '${inv.productName}${inv.isLowStock ? ' (!)' : ''}',
                            '${inv.available} pcs',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('export-csv-button'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _exporting
                          ? null
                          : () => _export(r, ExportFormat.csv),
                      icon: const Icon(Icons.table_chart_outlined),
                      label: Text(t('Export CSV', 'I-export CSV')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('export-pdf-button'),
                      onPressed: _exporting
                          ? null
                          : () => _export(r, ExportFormat.pdf),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(t('Export PDF', 'I-export PDF')),
                    ),
                  ),
                ],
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

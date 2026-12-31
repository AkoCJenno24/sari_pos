import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../domain/analytics.dart';

/// Tappable vertical Bar Chart for daily sales trend.
class SalesBarChart extends StatefulWidget {
  const SalesBarChart({super.key, required this.points});

  final List<SalesTrendPoint> points;

  @override
  State<SalesBarChart> createState() => _SalesBarChartState();
}

class _SalesBarChartState extends State<SalesBarChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant SalesBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex != null && _selectedIndex! >= widget.points.length) {
      _selectedIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final points = widget.points;
    if (points.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            t('No sales in this period.', 'Walang benta sa panahong ito.'),
            style: TextStyle(color: c.textSecondary),
          ),
        ),
      );
    }

    final maxSales = points.fold<int>(0, (m, p) => math.max(m, p.salesTotal));
    final activeIdx =
        _selectedIndex ??
        (points.length == 1
            ? 0
            : points.lastIndexWhere((p) => p.salesTotal > 0));
    final selected = activeIdx >= 0 && activeIdx < points.length
        ? points[activeIdx]
        : points.last;

    // Show sparse axis labels when there are many days so labels never collide.
    final labelStep = points.length <= 7
        ? 1
        : points.length <= 14
        ? 2
        : (points.length / 6).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('sales-chart-selection'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: c.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selected.dateKey,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.primaryStrong,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${pesos(selected.salesTotal)} · ${selected.saleCount} ${selected.saleCount == 1 ? t('sale', 'benta') : t('sales', 'benta')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: c.primaryStrong,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 152,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const chartHeight = 122.0;
              final barWidth = (constraints.maxWidth / points.length)
                  .clamp(10.0, 38.0)
                  .toDouble();
              final totalContentWidth = barWidth * points.length;
              final useScroll = totalContentWidth > constraints.maxWidth;

              Widget buildRow() => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: useScroll
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < points.length; i++)
                    _BarColumn(
                      width: useScroll
                          ? barWidth
                          : (constraints.maxWidth / points.length)
                                .floorToDouble(),
                      chartHeight: chartHeight,
                      fraction: maxSales > 0
                          ? points[i].salesTotal / maxSales
                          : 0.0,
                      selected: i == activeIdx,
                      showLabel:
                          i == 0 ||
                          i == points.length - 1 ||
                          i % labelStep == 0,
                      label: points[i].label,
                      primary: c.primary,
                      muted: c.primary.withValues(alpha: 0.32),
                      zeroTrack: c.border,
                      labelColor: c.textSecondary,
                      onTap: () => setState(() => _selectedIndex = i),
                    ),
                ],
              );

              return useScroll
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: buildRow(),
                    )
                  : buildRow();
            },
          ),
        ),
      ],
    );
  }
}

/// Tappable vertical Bar Chart for peak selling hours (PHT, UTC+8).
class PeakHoursBarChart extends StatefulWidget {
  const PeakHoursBarChart({super.key, required this.buckets});

  final List<HourlySalesBucket> buckets;

  @override
  State<PeakHoursBarChart> createState() => _PeakHoursBarChartState();
}

class _PeakHoursBarChartState extends State<PeakHoursBarChart> {
  int? _selectedHour;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    if (widget.buckets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            t('No hourly data yet.', 'Wala pang oras ng benta.'),
            style: TextStyle(color: c.textSecondary),
          ),
        ),
      );
    }

    final byHour = {for (final b in widget.buckets) b.hour: b};
    final minHour = math.min(6, widget.buckets.first.hour);
    final maxHour = math.max(21, widget.buckets.last.hour);
    final hours = [for (var h = minHour; h <= maxHour; h++) h];
    final maxSales = widget.buckets.fold<int>(
      0,
      (m, b) => math.max(m, b.salesTotal),
    );

    HourlySalesBucket best = widget.buckets.first;
    for (final b in widget.buckets) {
      if (b.salesTotal > best.salesTotal) best = b;
    }
    final activeHour = _selectedHour ?? best.hour;
    final activeBucket =
        byHour[activeHour] ??
        HourlySalesBucket(hour: activeHour, salesTotal: 0, saleCount: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: c.infoSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  activeHour == best.hour
                      ? '${t('Peak hour', 'Pinakamalakas')}: ${formatHourLabel(activeHour)}'
                      : formatHourLabel(activeHour),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.info,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${pesos(activeBucket.salesTotal)} · ${activeBucket.saleCount} ${activeBucket.saleCount == 1 ? t('sale', 'benta') : t('sales', 'benta')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: c.info,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 126,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const chartHeight = 96.0;
              final barWidth = (constraints.maxWidth / hours.length)
                  .clamp(12.0, 28.0)
                  .toDouble();
              final useScroll = barWidth * hours.length > constraints.maxWidth;

              Widget buildRow() => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: useScroll
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < hours.length; i++)
                    _BarColumn(
                      width: useScroll
                          ? barWidth
                          : (constraints.maxWidth / hours.length)
                                .floorToDouble(),
                      chartHeight: chartHeight,
                      fraction: maxSales > 0
                          ? (byHour[hours[i]]?.salesTotal ?? 0) / maxSales
                          : 0.0,
                      selected: hours[i] == activeHour,
                      showLabel:
                          i == 0 || i == hours.length - 1 || hours[i] % 3 == 0,
                      label: formatHourLabel(hours[i]).replaceAll(' ', ''),
                      primary: c.info,
                      muted: c.info.withValues(alpha: 0.3),
                      zeroTrack: c.border,
                      labelColor: c.textSecondary,
                      onTap: () => setState(() => _selectedHour = hours[i]),
                    ),
                ],
              );

              return useScroll
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: buildRow(),
                    )
                  : buildRow();
            },
          ),
        ),
      ],
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.width,
    required this.chartHeight,
    required this.fraction,
    required this.selected,
    required this.showLabel,
    required this.label,
    required this.primary,
    required this.muted,
    required this.zeroTrack,
    required this.labelColor,
    required this.onTap,
  });

  final double width;
  final double chartHeight;
  final double fraction;
  final bool selected;
  final bool showLabel;
  final String label;
  final Color primary;
  final Color muted;
  final Color zeroTrack;
  final Color labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final barHeight = fraction > 0
        ? math.max(6.0, chartHeight * fraction.clamp(0.0, 1.0))
        : 3.0;
    final barVisualWidth = math.max(6.0, math.min(width - 6, 22.0));

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: chartHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: barVisualWidth,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: fraction <= 0
                          ? zeroTrack
                          : (selected ? primary : muted),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 16,
                child: showLabel
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            color: selected ? primary : labelColor,
                            fontSize: 12,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Segmented horizontal bar showing Cash / GCash / Maya / Utang shares.
class PaymentMixBar extends StatelessWidget {
  const PaymentMixBar({super.key, required this.slices});

  final List<PaymentMixSlice> slices;

  Color _colorFor(BuildContext context, SariColors c, String method) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (method) {
      'cash' => c.primary,
      'gcash' => c.info,
      'maya' => sariMayaColor(dark: isDark),
      'utang' => c.warning,
      _ => c.textMuted,
    };
  }

  String _labelFor(Language t, String method) => switch (method) {
    'cash' => t('Cash', 'Cash'),
    'gcash' => 'GCash',
    'maya' => 'Maya',
    'utang' => t('Utang', 'Utang'),
    _ => method,
  };

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    if (slices.isEmpty) {
      return Text(
        t('No payments recorded.', 'Walang naitalang bayad.'),
        style: TextStyle(color: c.textSecondary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: slices
              .map(
                (s) =>
                    '${_labelFor(t, s.method)} ${s.sharePercent.toStringAsFixed(0)}%',
              )
              .join(', '),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (final s in slices)
                    Expanded(
                      flex: math.max(1, (s.sharePercent * 10).round()),
                      child: Container(color: _colorFor(context, c, s.method)),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (final s in slices) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _colorFor(context, c, s.method),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _labelFor(t, s.method),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  '${s.sharePercent.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  pesos(s.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

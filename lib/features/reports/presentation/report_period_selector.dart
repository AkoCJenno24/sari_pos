import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../domain/reports.dart';

String reportPresetLabel(Language t, ReportPreset preset) => switch (preset) {
  ReportPreset.today => t('Today', 'Ngayon'),
  ReportPreset.yesterday => t('Yesterday', 'Kahapon'),
  ReportPreset.last7Days => t('Last 7 days', '7 araw'),
  ReportPreset.thisWeek => t('This week', 'Linggong ito'),
  ReportPreset.thisMonth => t('This month', 'Buwang ito'),
  ReportPreset.lastMonth => t('Last month', 'Nakaraang buwan'),
  ReportPreset.custom => t('Custom', 'Custom'),
};

/// Shared period selector used by both Reports and Analytics so date presets,
/// custom ranges, effective date display, and free-plan cutoff notices stay
/// consistent across reporting screens.
class ReportPeriodSelector extends StatelessWidget {
  const ReportPeriodSelector({
    super.key,
    required this.keyPrefix,
    required this.presets,
    required this.selectedPreset,
    required this.effectiveStart,
    required this.effectiveEnd,
    required this.onSelectPreset,
    required this.onPickCustom,
    this.clampedCutoffDate,
  });

  final String keyPrefix;
  final List<ReportPreset> presets;
  final ReportPreset selectedPreset;
  final String effectiveStart;
  final String effectiveEnd;
  final ValueChanged<ReportPreset> onSelectPreset;
  final VoidCallback onPickCustom;
  final String? clampedCutoffDate;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final p in presets) ...[
                ChoiceChip(
                  key: ValueKey('$keyPrefix-${p.name}'),
                  visualDensity: VisualDensity.compact,
                  label: Text(reportPresetLabel(t, p)),
                  selected: selectedPreset == p,
                  onSelected: (_) => p == ReportPreset.custom
                      ? onPickCustom()
                      : onSelectPreset(p),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 13,
              color: c.textSecondary,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '$effectiveStart → $effectiveEnd',
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (clampedCutoffDate != null) ...[
          const SizedBox(height: 6),
          Container(
            key: const ValueKey('free-cutoff-banner'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: c.warningSoft,
              borderRadius: controlCorners,
            ),
            child: Text(
              t(
                'Free plan reports include $clampedCutoffDate onwards.',
                'Hanggang $clampedCutoffDate pataas lang sa free plan.',
              ),
              style: TextStyle(
                color: c.warning,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../app/design.dart';

/// Tappable KPI tile used on the dashboard grid.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.compact,
    this.valueColor,
    this.subtitle,
    this.subtitleColor,
    this.semanticHint,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool compact;
  final Color? valueColor;
  final String? subtitle;
  final Color? subtitleColor;
  final String? semanticHint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        hint: semanticHint,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: corners,
            boxShadow: context.cardShadow,
          ),
          child: Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: corners,
              side: BorderSide(color: c.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Container(
                constraints: BoxConstraints(minHeight: compact ? 66 : 78),
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: compact ? 7 : 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: innerCorners,
                          ),
                          child: Icon(icon, color: iconColor, size: 16),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.captionStyle.copyWith(
                              color: c.textSecondary,
                              fontSize: 13,
                              height: 1.15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 6 : 9),
                    MoneyText(
                      value,
                      style: context.kpiAmountStyle.copyWith(color: valueColor),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: context.captionStyle.copyWith(
                          color: subtitleColor,
                          height: 1.2,
                          fontWeight: subtitleColor != null
                              ? FontWeight.w600
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

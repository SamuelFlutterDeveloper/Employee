import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Compact summary row showing total matching employees, active count,
/// and 5+ years count, styled cleanly for both Light and Dark themes.
class SummaryStatsBar extends StatelessWidget {
  const SummaryStatsBar({
    super.key,
    required this.total,
    required this.activeLoaded,
    required this.highlightedLoaded,
    required this.loadedCount,
  });

  final int total;
  final int activeLoaded;
  final int highlightedLoaded;
  final int loadedCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isPartial = loadedCount < total;

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Total',
            value: total.toString(),
            icon: Icons.groups_rounded,
            color: colors.primary,
            backgroundColor: colors.surface,
            borderColor: colors.cardBorder,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            label: isPartial ? 'Active*' : 'Active',
            value: activeLoaded.toString(),
            icon: Icons.person_outline_rounded,
            color: colors.activeText,
            backgroundColor: colors.surface,
            borderColor: colors.cardBorder,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            label: isPartial ? '5+ yrs*' : '5+ yrs',
            value: highlightedLoaded.toString(),
            icon: Icons.verified_rounded,
            color: colors.highlightText,
            backgroundColor: colors.highlightBg,
            borderColor: colors.highlightBorder,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.borderColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: colors.shadowColor,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

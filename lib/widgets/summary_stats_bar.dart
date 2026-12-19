import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Compact summary row showing total matching employees, active loaded count,
/// and how many loaded employees qualify for the green 5+ years highlight.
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
    final isPartial = loadedCount < total;

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Total',
            value: total.toString(),
            icon: Icons.groups_rounded,
            color: AppTheme.primary,
            backgroundColor: Colors.white,
            borderColor: AppTheme.cardBorder,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            label: isPartial ? 'Active*' : 'Active',
            value: activeLoaded.toString(),
            icon: Icons.person_outline_rounded,
            color: AppTheme.activeText,
            backgroundColor: Colors.white,
            borderColor: AppTheme.cardBorder,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            label: isPartial ? '5+ yrs*' : '5+ yrs',
            value: highlightedLoaded.toString(),
            icon: Icons.verified_rounded,
            color: AppTheme.highlightText,
            backgroundColor: AppTheme.highlightBg,
            borderColor: AppTheme.highlightBorder,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 17,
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
                    color: color.withValues(alpha: 0.78),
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

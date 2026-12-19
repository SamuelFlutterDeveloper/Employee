import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/employee.dart';

/// Displays a single employee in the directory list.
///
/// Active employees with more than 5 completed years (`employee.shouldHighlight`)
/// are highlighted in emerald green with a left accent bar, soft tinted
/// background, green avatar ring, and a `"5+ yrs • Highlighted"` badge.
class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    super.key,
    required this.employee,
    required this.onTap,
  });

  final Employee employee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final highlighted = employee.shouldHighlight;

    final backgroundColor = highlighted ? AppTheme.highlightBg : Colors.white;
    final borderColor =
        highlighted ? AppTheme.highlightBorder : AppTheme.cardBorder;
    final borderWidth = highlighted ? 1.5 : 1.0;

    return Semantics(
      label: highlighted
          ? '${employee.name}, ${employee.position}, active with ${employee.tenureLabel}, highlighted'
          : '${employee.name}, ${employee.position}, ${employee.status.label}, ${employee.tenureLabel}',
      button: true,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (highlighted)
                  Container(
                    width: 6,
                    color: AppTheme.highlightAccent,
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Avatar(
                              initials: employee.initials,
                              highlighted: highlighted,
                              isActive: employee.isActive,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          employee.name,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: highlighted
                                                ? AppTheme.highlightText
                                                : AppTheme.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _StatusBadge(
                                        status: employee.status,
                                        highlighted: highlighted,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${employee.position} · ${employee.department}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color: highlighted
                                          ? AppTheme.highlightAccent
                                          : AppTheme.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.mail_outline_rounded,
                                        size: 14,
                                        color: highlighted
                                            ? AppTheme.highlightAccent
                                                .withValues(alpha: 0.85)
                                            : AppTheme.textMuted,
                                      ),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          employee.email,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppTheme.textMuted,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _InfoPill(
                              icon: Icons.calendar_today_rounded,
                              label: 'Joined ${employee.employmentDate}',
                              highlighted: highlighted,
                            ),
                            _InfoPill(
                              icon: Icons.work_history_outlined,
                              label: employee.tenureLabel,
                              highlighted: highlighted,
                            ),
                            if (highlighted)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.highlightAccent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      '5+ yrs Highlighted',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.initials,
    required this.highlighted,
    required this.isActive,
  });

  final String initials;
  final bool highlighted;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final bgColor = highlighted
        ? AppTheme.highlightAccent
        : (isActive ? AppTheme.primary.withValues(alpha: 0.1) : AppTheme.inactiveBg);
    final fgColor = highlighted
        ? Colors.white
        : (isActive ? AppTheme.primary : AppTheme.textMuted);

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: highlighted
            ? Border.all(color: AppTheme.highlightBadgeBg, width: 2.5)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: fgColor,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.status,
    required this.highlighted,
  });

  final EmployeeStatus status;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final isActive = status == EmployeeStatus.active;
    final bgColor = highlighted
        ? AppTheme.highlightBadgeBg
        : (isActive ? AppTheme.activeBg : AppTheme.inactiveBg);
    final fgColor = highlighted
        ? AppTheme.highlightText
        : (isActive ? AppTheme.activeText : AppTheme.inactiveText);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fgColor,
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.highlighted,
  });

  final IconData icon;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final bgColor = highlighted
        ? Colors.white.withValues(alpha: 0.78)
        : AppTheme.surfaceBackground;
    final fgColor =
        highlighted ? AppTheme.highlightText : AppTheme.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: highlighted
            ? Border.all(color: AppTheme.highlightBorder.withValues(alpha: 0.45))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: fgColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}

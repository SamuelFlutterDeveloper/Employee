import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/employee.dart';

/// Modern CRM employee card supporting both Light and Dark themes.
///
/// Active employees with more than 5 completed years (`employee.shouldHighlight`)
/// stand out in emerald green with a tinted card surface, green border, left
/// accent strip, gradient avatar, and a crisp `5+ yrs` verified badge.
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
    final colors = context.appColors;
    final highlighted = employee.shouldHighlight;

    final cardColor = highlighted ? colors.highlightBg : colors.surface;
    final borderColor =
        highlighted ? colors.highlightBorder : colors.cardBorder;

    return Semantics(
      label: highlighted
          ? '${employee.name}, ${employee.position}, active with ${employee.tenureLabel}'
          : '${employee.name}, ${employee.position}, ${employee.status.label}, ${employee.tenureLabel}',
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: highlighted
                  ? colors.highlightAccent.withValues(alpha: 0.10)
                  : colors.shadowColor,
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: borderColor,
              width: highlighted ? 1.5 : 1.0,
            ),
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
                      width: 5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            colors.highlightBorder,
                            colors.highlightAccent,
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 12, 13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top row: Avatar + Name/Role + Status + Chevron
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _AvatarWithDot(
                                initials: employee.initials,
                                highlighted: highlighted,
                                isActive: employee.isActive,
                                cardColor: cardColor,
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
                                              letterSpacing: -0.2,
                                              color: highlighted
                                                  ? colors.highlightText
                                                  : colors.textPrimary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        _StatusChip(
                                          status: employee.status,
                                          highlighted: highlighted,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      employee.position,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: highlighted
                                            ? colors.highlightAccent
                                            : colors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: highlighted
                                                ? colors.highlightBadgeBg
                                                    .withValues(alpha: 0.75)
                                                : colors.surfaceSubtle,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            employee.department,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: highlighted
                                                  ? colors.highlightText
                                                  : colors.textSecondary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.calendar_today_rounded,
                                          size: 11.5,
                                          color: colors.textMuted,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            employee.employmentDate,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              color: colors.textMuted,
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
                              const SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 22,
                                color: highlighted
                                    ? colors.highlightAccent
                                        .withValues(alpha: 0.7)
                                    : colors.textMuted.withValues(alpha: 0.7),
                              ),
                            ],
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: highlighted
                                  ? colors.highlightBorder
                                      .withValues(alpha: 0.25)
                                  : colors.divider,
                            ),
                          ),

                          // Bottom footer: Email + Tenure pill
                          Row(
                            children: [
                              Icon(
                                Icons.mail_outline_rounded,
                                size: 14.5,
                                color: highlighted
                                    ? colors.highlightAccent
                                    : colors.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  employee.email,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textMuted,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (highlighted)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.highlightAccent,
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
                                        '5+ yrs',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceSubtle,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.schedule_rounded,
                                        size: 12.5,
                                        color: colors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        employee.tenureLabel,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: colors.textSecondary,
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
      ),
    );
  }
}

class _AvatarWithDot extends StatelessWidget {
  const _AvatarWithDot({
    required this.initials,
    required this.highlighted,
    required this.isActive,
    required this.cardColor,
  });

  final String initials;
  final bool highlighted;
  final bool isActive;
  final Color cardColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: highlighted
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.highlightBorder,
                        colors.highlightAccent,
                      ],
                    )
                  : null,
              color: highlighted
                  ? null
                  : (isActive
                      ? colors.primary.withValues(alpha: 0.12)
                      : colors.inactiveBg),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: highlighted
                    ? Colors.white
                    : (isActive ? colors.primary : colors.textMuted),
              ),
            ),
          ),
          Positioned(
            right: 1,
            bottom: 1,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: isActive ? colors.highlightBorder : colors.textMuted,
                shape: BoxShape.circle,
                border: Border.all(color: cardColor, width: 2.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
    required this.highlighted,
  });

  final EmployeeStatus status;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isActive = status == EmployeeStatus.active;
    final bgColor = highlighted
        ? colors.highlightBadgeBg
        : (isActive ? colors.activeBg : colors.inactiveBg);
    final fgColor = highlighted
        ? colors.highlightText
        : (isActive ? colors.activeText : colors.inactiveText);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fgColor,
        ),
      ),
    );
  }
}

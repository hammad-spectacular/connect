import 'package:flutter/material.dart';

import '../models/study_group.dart';
import '../theme/app_theme.dart';

/// Animated KPI tile used by the overview tab.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    this.caption,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color accent;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(color: accent.withValues(alpha: 0.22)),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(height: AppSpacing.lg),
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: value.toDouble()),
            builder: (context, animated, _) => Text(
              animated.round().toString(),
              style: TextStyle(
                fontSize: 28,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                color: context.titleColor,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.mutedText,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(
              caption!,
              style: TextStyle(
                fontSize: 10.5,
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Horizontal bars showing how groups are distributed across departments.
class DepartmentMix extends StatelessWidget {
  const DepartmentMix({
    super.key,
    required this.entries,
    required this.total,
  });

  /// Department name to number of groups.
  final Map<String, int> entries;
  final int total;

  @override
  Widget build(BuildContext context) {
    final active = entries.entries.where((entry) => entry.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Department mix',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '$total group${total == 1 ? '' : 's'}',
                style: TextStyle(fontSize: 11.5, color: context.mutedText),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (active.isEmpty)
            Text(
              'No department activity yet.',
              style: TextStyle(fontSize: 12.5, color: context.mutedText),
            )
          else
            for (var i = 0; i < active.length; i++) ...[
              _bar(context, active[i].key, active[i].value, total),
              if (i != active.length - 1) const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, String department, int count, int total) {
    final color = AppGradients.forDepartment(department);
    final fraction = total == 0 ? 0.0 : count / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                department,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$count · ${(fraction * 100).round()}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.mutedText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: fraction),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 7,
              backgroundColor: context.borderColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}

/// Short list of the next sessions across all groups.
class UpcomingSessions extends StatelessWidget {
  const UpcomingSessions({super.key, required this.groups, this.maxItems = 3});

  final List<StudyGroup> groups;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final sorted = [...groups]
      ..sort((a, b) => a.sessionDate.compareTo(b.sessionDate));
    final upcoming = sorted.take(maxItems).toList();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upcoming sessions',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (upcoming.isEmpty)
            Text(
              'No sessions scheduled yet.',
              style: TextStyle(fontSize: 12.5, color: context.mutedText),
            )
          else
            for (var i = 0; i < upcoming.length; i++) ...[
              _sessionRow(context, upcoming[i]),
              if (i != upcoming.length - 1) ...[
                const SizedBox(height: AppSpacing.md),
                Divider(color: context.borderColor),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
        ],
      ),
    );
  }

  Widget _sessionRow(BuildContext context, StudyGroup group) {
    final accent = AppGradients.forDepartment(group.department);
    final date = DateTime.tryParse(group.sessionDate);
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    return Row(
      children: [
        Container(
          width: 42,
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(color: accent.withValues(alpha: 0.22)),
          ),
          child: Column(
            children: [
              Text(
                date == null ? '—' : '${date.day}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
              Text(
                date == null ? 'TBD' : months[date.month - 1],
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: accent.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${group.location}  ·  ${group.members.length}/${group.maxMembers} seats',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, color: context.mutedText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

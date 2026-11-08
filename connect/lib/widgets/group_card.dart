import 'package:flutter/material.dart';

import '../models/study_group.dart';
import '../theme/app_theme.dart';
import 'gradient_button.dart';
import 'member_avatar.dart';

/// Rich card representing a study group in the browse and my-groups lists.
class GroupCard extends StatefulWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.currentUser,
    required this.onJoinToggle,
    required this.onChat,
    required this.onDelete,
    required this.onWhatsApp,
    this.isGuest = false,
    this.onRequireSignIn,
  });

  final StudyGroup group;
  final String currentUser;
  final VoidCallback onJoinToggle;
  final VoidCallback onChat;
  final VoidCallback onDelete;
  final VoidCallback onWhatsApp;

  /// Guests can read the card but every membership action asks them to sign in.
  final bool isGuest;
  final VoidCallback? onRequireSignIn;

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final accent = AppGradients.forDepartment(group.department);
    final isMember = group.isMember(widget.currentUser);
    final isCreator = group.isCreator(widget.currentUser);
    final isFull = group.isFull;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 14),
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                _hovered ? accent.withValues(alpha: 0.45) : context.borderColor,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.16),
                    blurRadius: 26,
                    offset: const Offset(0, 12),
                  ),
                ]
              : AppShadows.soft(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 3.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accent.withValues(alpha: 0.15)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DepartmentBadge(
                          department: group.department,
                          color: accent,
                        ),
                        const SizedBox(width: 8),
                        _StatusPill(
                          isMember: isMember,
                          isFull: isFull,
                          spotsLeft: group.spotsLeft,
                        ),
                        const Spacer(),
                        if (isCreator)
                          _IconAction(
                            icon: Icons.delete_outline_rounded,
                            tooltip: 'Delete group',
                            color: AppColors.danger,
                            onTap: widget.onDelete,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${group.subject}  ·  led by ${group.createdBy}',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.mutedText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      group.description,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: context.isDark
                            ? AppColors.darkTextPrimary.withValues(alpha: 0.86)
                            : AppColors.textPrimary.withValues(alpha: 0.82),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaChip(
                          icon: Icons.location_on_outlined,
                          label: group.location,
                        ),
                        _MetaChip(
                          icon: Icons.event_outlined,
                          label: 'Session ${group.sessionDate}',
                        ),
                        if (group.expiryDate.isNotEmpty &&
                            group.expiryDate != 'N/A')
                          _MetaChip(
                            icon: Icons.hourglass_bottom_rounded,
                            label: 'Join by ${group.expiryDate}',
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.subtleFill.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              AvatarStack(names: group.members, size: 30),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${group.members.length} of ${group.maxMembers} seats filled',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isFull
                                          ? 'This circle is full'
                                          : '${group.spotsLeft} spot${group.spotsLeft == 1 ? '' : 's'} still open',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: context.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.12),
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                                child: Text(
                                  '${(group.fillRatio * 100).round()}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 650),
                              curve: Curves.easeOutCubic,
                              tween: Tween(begin: 0, end: group.fillRatio),
                              builder: (context, value, _) =>
                                  LinearProgressIndicator(
                                value: value,
                                minHeight: 6,
                                backgroundColor: context.borderColor,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(accent),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (isMember)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onJoinToggle,
                              icon: const Icon(Icons.logout_rounded, size: 17),
                              label: const Text('Leave'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                side: BorderSide(
                                  color:
                                      AppColors.danger.withValues(alpha: 0.35),
                                ),
                                backgroundColor:
                                    AppColors.danger.withValues(alpha: 0.04),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: GradientButton(
                              label: widget.isGuest
                                  ? 'Sign in to join'
                                  : isFull
                                      ? 'Group full'
                                      : 'Join group',
                              icon: widget.isGuest || isFull
                                  ? Icons.lock_outline_rounded
                                  : Icons.add_rounded,
                              height: 43,
                              onPressed: widget.isGuest
                                  ? widget.onRequireSignIn
                                  : isFull
                                      ? null
                                      : widget.onJoinToggle,
                            ),
                          ),
                        if (isMember) ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onChat,
                              icon: const Icon(
                                Icons.forum_outlined,
                                size: 17,
                              ),
                              label: const Text('Group chat'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: context.brandColor,
                                side: BorderSide(
                                  color: context.brandColor
                                      .withValues(alpha: 0.32),
                                ),
                                backgroundColor:
                                    context.brandColor.withValues(alpha: 0.06),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        _IconAction(
                          icon: Icons.chat_bubble_outline_rounded,
                          tooltip: 'Message on WhatsApp',
                          color: AppColors.success,
                          onTap: widget.onWhatsApp,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DepartmentBadge extends StatelessWidget {
  const _DepartmentBadge({required this.department, required this.color});

  final String department;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            department,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.isMember,
    required this.isFull,
    required this.spotsLeft,
  });

  final bool isMember;
  final bool isFull;
  final int spotsLeft;

  @override
  Widget build(BuildContext context) {
    final color = isMember
        ? AppColors.success
        : isFull
            ? AppColors.warning
            : context.mutedText;
    final label = isMember
        ? 'Joined'
        : isFull
            ? 'Full'
            : '$spotsLeft open';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: context.subtleFill.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: context.mutedText),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: context.mutedText),
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Container(
          width: 43,
          height: 43,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: color.withValues(alpha: 0.22)),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

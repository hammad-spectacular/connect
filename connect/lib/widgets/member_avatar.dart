import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rounded gradient avatar built from a member's initials.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    this.size = 34,
    this.showOnlineDot = false,
    this.borderColor,
  });

  final String name;
  final double size;
  final bool showOnlineDot;
  final Color? borderColor;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppGradients.memberAvatar(name),
        borderRadius: BorderRadius.circular(size * 0.36),
        boxShadow: [
          BoxShadow(
            color: AppGradients.memberAvatar(name)
                .colors
                .first
                .withValues(alpha: 0.28),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.14),
          ),
        ],
      ),
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );

    if (!showOnlineDot) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: size * 0.3,
            height: size * 0.3,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor ?? context.cardColor,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Overlapping row of avatars with a "+n" overflow chip.
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.names,
    this.size = 28,
    this.maxVisible = 4,
  });

  final List<String> names;
  final double size;
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final visible = names.take(maxVisible).toList();
    final overflow = names.length - visible.length;
    final step = size * 0.66;
    final width =
        size + step * (visible.length - 1) + (overflow > 0 ? step : 0);

    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < visible.length; i++)
            Positioned(
              left: i * (size * 0.66),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  shape: BoxShape.circle,
                ),
                child: MemberAvatar(name: visible[i], size: size - 4),
              ),
            ),
          if (overflow > 0)
            Positioned(
              left: visible.length * (size * 0.66),
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.subtleFill,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.borderColor),
                ),
                child: Text(
                  '+$overflow',
                  style: TextStyle(
                    fontSize: size * 0.32,
                    fontWeight: FontWeight.w700,
                    color: context.mutedText,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'gradient_button.dart';

/// Friendly placeholder shown when a list has nothing to display.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: compact ? AppSpacing.xl : AppSpacing.huge,
      ),
      decoration: BoxDecoration(
        color:
            context.cardColor.withValues(alpha: context.isDark ? 0.55 : 0.75),
        borderRadius: AppRadii.card,
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 52 : 64,
            height: compact ? 52 : 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.brandColor.withValues(alpha: 0.22),
                  AppColors.violet.withValues(alpha: 0.14),
                ],
              ),
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: context.brandColor.withValues(alpha: 0.20),
              ),
            ),
            child: Icon(
              icon,
              size: compact ? 24 : 30,
              color: context.brandColor,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: context.mutedText,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.lg),
            GradientButton(
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
              height: 44,
              icon: Icons.add_rounded,
            ),
          ],
        ],
      ),
    );
  }
}

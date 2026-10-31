import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/theme_scope.dart';

/// Small pill button that flips between light and dark mode.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final controller = ThemeScope.maybeOf(context);

    return Tooltip(
      message: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: controller?.toggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.all(compact ? 8 : 10),
          decoration: BoxDecoration(
            color: context.subtleFill,
            shape: BoxShape.circle,
            border: Border.all(color: context.borderColor),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => RotationTransition(
              turns: Tween<double>(begin: 0.6, end: 1).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(isDark),
              size: compact ? 18 : 20,
              color: isDark ? const Color(0xFFFBBF24) : context.brandColor,
            ),
          ),
        ),
      ),
    );
  }
}

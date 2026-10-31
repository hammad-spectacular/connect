import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The Connect logo mark: a rounded gradient tile with a hub glyph.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 38,
    this.showWordmark = false,
    this.wordmarkColor,
    this.tagline,
  });

  final double size;
  final bool showWordmark;
  final Color? wordmarkColor;
  final String? tagline;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.32),
            blurRadius: size * 0.5,
            offset: Offset(0, size * 0.18),
          ),
        ],
      ),
      child: Icon(
        Icons.hub_rounded,
        size: size * 0.56,
        color: Colors.white,
      ),
    );

    if (!showWordmark) return mark;

    final color = wordmarkColor ?? context.titleColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  color: color,
                  fontSize: size * 0.52,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
                children: const [
                  TextSpan(text: 'Connect'),
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: AppColors.violet),
                  ),
                ],
              ),
            ),
            if (tagline != null)
              Text(
                tagline!,
                style: TextStyle(
                  color: context.mutedText,
                  fontSize: size * 0.28,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.1,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

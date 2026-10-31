import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Soft, slowly drifting colour blobs painted behind a page.
///
/// The background is intentionally low-contrast so content always reads
/// clearly, but it gives every screen the same warm studio feel.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    this.intensity = 1,
    this.animate = true,
  });

  final Widget child;
  final double intensity;
  final bool animate;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _BlobPainter(
                      progress: _controller.value,
                      isDark: isDark,
                      intensity: widget.intensity,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _BlobPainter extends CustomPainter {
  _BlobPainter({
    required this.progress,
    required this.isDark,
    required this.intensity,
  });

  final double progress;
  final bool isDark;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * math.pi * 2;
    final baseAlpha = (isDark ? 0.20 : 0.16) * intensity;

    void blob(Offset center, double radius, Color color, double alpha) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    final w = size.width;
    final h = size.height;
    final shortest = math.min(w, h);

    blob(
      Offset(
        w * 0.14 + math.sin(t) * w * 0.04,
        h * 0.08 + math.cos(t * 0.8) * h * 0.04,
      ),
      shortest * 0.62,
      isDark ? const Color(0xFF4F46E5) : const Color(0xFF818CF8),
      baseAlpha,
    );

    blob(
      Offset(
        w * 0.92 + math.cos(t * 0.7) * w * 0.05,
        h * 0.26 + math.sin(t) * h * 0.05,
      ),
      shortest * 0.55,
      isDark ? const Color(0xFF7C3AED) : const Color(0xFFC4B5FD),
      baseAlpha * 0.9,
    );

    blob(
      Offset(
        w * 0.62 + math.sin(t * 0.6) * w * 0.06,
        h * 0.96 + math.cos(t * 0.5) * h * 0.04,
      ),
      shortest * 0.58,
      isDark ? const Color(0xFF0E7490) : const Color(0xFFFCD34D),
      baseAlpha * 0.55,
    );
  }

  @override
  bool shouldRepaint(_BlobPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.intensity != intensity;
  }
}

/// Standard page frame: ambient backdrop, safe area, centred content column.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.child,
    this.maxWidth = 1040,
    this.padding,
    this.showAppBar = false,
    this.appBar,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool showAppBar;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: showAppBar ? appBar : null,
      body: AmbientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: padding ??
                    const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.xl,
                    ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/text_styles.dart';

/// Sits over the app while it starts. The wallet is drawn stroke first, the
/// notes slide up out of it and the name fades in underneath; once the app
/// behind is ready, the wallet flies at the viewer and the app shows through.
class AnimatedSplash extends StatefulWidget {
  const AnimatedSplash({
    super.key,
    required this.ready,
    required this.onDone,
    this.palette,
  });

  /// True once the app behind the splash can be shown.
  final bool ready;
  final VoidCallback onDone;

  /// The saved theme's palette. Null follows the phone, like the native
  /// launch screen before it.
  final KamPalette? palette;

  @override
  State<AnimatedSplash> createState() => _AnimatedSplashState();
}

class _AnimatedSplashState extends State<AnimatedSplash>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void initState() {
    super.initState();
    _intro.forward().whenComplete(_leaveIfReady);
    _exit.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    });
  }

  @override
  void didUpdateWidget(AnimatedSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    _leaveIfReady();
  }

  void _leaveIfReady() {
    if (widget.ready && _intro.isCompleted && !_exit.isAnimating) {
      _exit.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette =
        widget.palette ??
        (MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? KamPalette.amoled
            : KamPalette.light);

    final outline = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, 0.52, curve: Curves.easeInOutCubic),
    );
    final notes = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.4, 0.78, curve: Curves.easeOutBack),
    );
    final title = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.62, 0.92, curve: Curves.easeOutCubic),
    );
    final fly = CurvedAnimation(parent: _exit, curve: Curves.easeInCubic);

    return AnimatedBuilder(
      animation: Listenable.merge([_intro, _exit]),
      builder: (context, _) {
        final leaving = fly.value;
        return IgnorePointer(
          ignoring: _exit.isAnimating,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Opacity(
                opacity: 1 - const Interval(0.3, 0.8).transform(leaving),
                child: ColoredBox(color: palette.bg),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: 1 - const Interval(0.75, 1).transform(leaving),
                      child: Transform.scale(
                        scale: lerpDouble(1, 22, leaving)!,
                        child: CustomPaint(
                          size: const Size.square(132),
                          painter: _WalletPainter(
                            outline: outline.value,
                            notes: notes.value,
                            color: palette.textPrimary,
                            background: palette.bg,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Opacity(
                      opacity:
                          title.value *
                          (1 - const Interval(0, 0.15).transform(leaving)),
                      child: Transform.translate(
                        offset: Offset(0, 14 * (1 - title.value)),
                        child: Text(
                          'كام',
                          textDirection: TextDirection.rtl,
                          style: AppTextStyles.displayMedium.copyWith(
                            color: palette.textPrimary,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The app's wallet mark, on a 100 x 100 grid.
class _WalletPainter extends CustomPainter {
  const _WalletPainter({
    required this.outline,
    required this.notes,
    required this.color,
    required this.background,
  });

  final double outline;
  final double notes;
  final Color color;
  final Color background;

  static final RRect _body = RRect.fromRectAndRadius(
    const Rect.fromLTRB(12, 34, 84, 88),
    const Radius.circular(11),
  );
  static final RRect _clasp = RRect.fromRectAndRadius(
    const Rect.fromLTRB(60, 52, 92, 70),
    const Radius.circular(9),
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);

    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    // Notes rise from inside the wallet, so they are clipped at its top edge.
    if (notes > 0) {
      canvas.save();
      canvas.clipRect(const Rect.fromLTRB(0, 0, 100, 36));
      final rise = 26 * (1 - notes.clamp(0.0, 1.2));
      for (final (angle, left) in [(-0.5, 30.0), (-0.36, 40.0)]) {
        canvas.save();
        canvas.translate(left, 40 + rise);
        canvas.rotate(angle);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, -6, 44, 22),
            const Radius.circular(5),
          ),
          Paint()..color = color.withValues(alpha: left == 30 ? 0.55 : 1),
        );
        canvas.restore();
      }
      canvas.restore();
    }

    final bodyPath = Path()..addRRect(_body);
    final filled = const Interval(0.7, 1).transform(outline);
    if (filled > 0) {
      canvas.drawPath(bodyPath, fill..color = color.withValues(alpha: filled));
    }
    for (final metric in bodyPath.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * outline), stroke);
    }

    if (filled > 0) {
      final cut = Paint()..color = background.withValues(alpha: filled);
      canvas.drawRRect(_clasp.inflate(3.5), cut);
      canvas.drawRRect(
        _clasp,
        Paint()..color = color.withValues(alpha: filled),
      );
      canvas.drawCircle(const Offset(72, 61), 3.6, cut);
    }
  }

  @override
  bool shouldRepaint(_WalletPainter old) =>
      old.outline != outline ||
      old.notes != notes ||
      old.color != color ||
      old.background != background;
}

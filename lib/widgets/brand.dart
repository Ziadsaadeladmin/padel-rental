import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Wide capitals on screen, normal words for screen readers.
class Headline extends StatelessWidget {
  const Headline(
    this.text, {
    super.key,
    this.size = 16,
    this.color = AppColors.cobalt,
    this.maxLines,
  });

  final String text;
  final double size;
  final Color color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    semanticsLabel: text,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: displayStyle(size, color: color),
  );
}

/// The app's mark: a padel racket with a ball above it.
/// [lift] runs from 0 (ball touching the racket) to 1 (top of its bounce).
class RacketMark extends StatelessWidget {
  const RacketMark({super.key, this.size = 96, this.lift = 0.35});

  final double size;
  final double lift;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _RacketPainter(lift)),
  );
}

class _RacketPainter extends CustomPainter {
  const _RacketPainter(this.lift);

  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final white = Paint()..color = Colors.white;
    final head = Rect.fromCenter(
      center: Offset(s * .5, s * .53),
      width: s * .48,
      height: s * .46,
    );
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTRB(s * .452, s * .82, s * .548, s),
      Radius.circular(s * .03),
    );
    final throat = Path()
      ..moveTo(s * .30, s * .64)
      ..lineTo(s * .70, s * .64)
      ..lineTo(s * .548, s * .88)
      ..lineTo(s * .452, s * .88)
      ..close();
    // The open throat and grip collar are what set a padel racket apart.
    final holes = Path()
      ..moveTo(s * .425, s * .775)
      ..lineTo(s * .575, s * .775)
      ..lineTo(s * .5, s * .85)
      ..close()
      ..addRect(Rect.fromLTRB(s * .44, s * .885, s * .56, s * .9));
    for (final (row, count) in const [
      (-2, 3),
      (-1, 4),
      (0, 5),
      (1, 4),
      (2, 3),
    ]) {
      for (var i = 0; i < count; i++) {
        holes.addOval(
          Rect.fromCircle(
            center: Offset(
              s * (.5 + (i - (count - 1) / 2) * .076),
              s * (.51 + row * .068),
            ),
            radius: s * .018,
          ),
        );
      }
    }
    // Subtracting the holes lets any background show through them.
    final racket = Path.combine(
      PathOperation.difference,
      Path.combine(
        PathOperation.union,
        Path()..addOval(head),
        Path.combine(PathOperation.union, throat, Path()..addRRect(handle)),
      ),
      holes,
    );
    canvas.drawPath(racket, white);

    // The ball flattens slightly as it meets the racket.
    final squash = (1 - lift * 5).clamp(0.0, 1.0) * .18;
    final radius = s * .07;
    final height = radius * 2 * (1 - squash);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * .5, head.top - height / 2 - lift * s * .16),
        width: radius * 2 * (1 + squash),
        height: height,
      ),
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(_RacketPainter old) => old.lift != lift;
}

/// The mark with its ball bouncing. Stands still under reduced motion.
class BallLoader extends StatefulWidget {
  const BallLoader({super.key, this.size = 120});

  final double size;

  @override
  State<BallLoader> createState() => _BallLoaderState();
}

class _BallLoaderState extends State<BallLoader>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = .25;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final t = _controller.value;
      // A parabola is how a real ball moves between two bounces.
      return RacketMark(size: widget.size, lift: 4 * t * (1 - t));
    },
  );
}

/// Cobalt surface with the faint lines of a padel court seen from above.
class CourtBackground extends StatelessWidget {
  const CourtBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.cobalt,
    child: CustomPaint(painter: const _CourtPainter(), child: child),
  );
}

class _CourtPainter extends CustomPainter {
  const _CourtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    // Court proportions are 10 m by 20 m, service lines 6.95 m from the net.
    final width = math.min(size.width * .86, 420.0);
    final height = width * 2;
    final court = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: width,
      height: height,
    );
    final service = height * 6.95 / 20;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(court, line)
      ..drawLine(court.centerLeft, court.centerRight, line);
    for (final y in [court.center.dy - service, court.center.dy + service]) {
      canvas.drawLine(Offset(court.left, y), Offset(court.right, y), line);
    }
    canvas.drawLine(
      Offset(court.center.dx, court.center.dy - service),
      Offset(court.center.dx, court.center.dy + service),
      line,
    );
  }

  @override
  bool shouldRepaint(_CourtPainter old) => false;
}

/// Full-screen loading view, also used when the app cannot start.
class SplashView extends StatelessWidget {
  const SplashView({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CourtBackground(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onRetry == null)
              const BallLoader(size: 140)
            else
              const RacketMark(size: 140),
            const SizedBox(height: 24),
            const Headline('Padel', size: 30, color: Colors.white),
            const Headline('Rental', size: 30, color: AppColors.gold),
            const SizedBox(height: 20),
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  message ?? 'Loading',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: Colors.white),
                ),
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.ink,
                ),
                onPressed: onRetry,
                child: const ButtonLabel('Try again'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Covers the screen while [action] runs, then returns its result or error.
Future<T> withLoading<T>(
  BuildContext context,
  String message,
  Future<T> Function() action,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, _, _) =>
        PopScope(canPop: false, child: SplashView(message: message)),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
  navigator.push(route);
  try {
    return await action();
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}

/// Button text in the headline style.
class ButtonLabel extends StatelessWidget {
  const ButtonLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), semanticsLabel: text);
}

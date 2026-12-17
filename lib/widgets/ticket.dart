import 'package:flutter/material.dart';

import '../theme.dart';

/// A card shaped like a ticket: two parts joined by a perforated line with a
/// notch cut from each side.
class Ticket extends StatelessWidget {
  const Ticket({
    super.key,
    required this.top,
    required this.bottom,
    this.color = Colors.white,
    this.perforation = AppColors.line,
  });

  final Widget top;
  final Widget bottom;
  final Color color;
  final Color perforation;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _half(isTop: true, child: top),
      _half(isTop: false, child: bottom),
    ],
  );

  Widget _half({required bool isTop, required Widget child}) => ClipPath(
    clipper: _TicketClipper(isTop: isTop),
    child: ColoredBox(
      color: color,
      child: CustomPaint(
        painter: isTop ? null : _PerforationPainter(perforation),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, isTop ? 16 : 14, 16, 16),
          child: child,
        ),
      ),
    ),
  );
}

const _notch = 8.0;

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.isTop});

  final bool isTop;

  @override
  Path getClip(Size size) {
    const corner = Radius.circular(16);
    final rect = Offset.zero & size;
    final edge = isTop ? size.height : 0.0;
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: isTop ? corner : Radius.zero,
          topRight: isTop ? corner : Radius.zero,
          bottomLeft: isTop ? Radius.zero : corner,
          bottomRight: isTop ? Radius.zero : corner,
        ),
      ),
      Path()
        ..addOval(Rect.fromCircle(center: Offset(0, edge), radius: _notch))
        ..addOval(
          Rect.fromCircle(center: Offset(size.width, edge), radius: _notch),
        ),
    );
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.isTop != isTop;
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var x = _notch + 6; x < size.width - _notch - 6; x += 9) {
      canvas.drawLine(Offset(x, .75), Offset(x + 5, .75), paint);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.color != color;
}

import 'package:flutter/material.dart';

import 'theme.dart';

/// A teal panel that looks like the back of an envelope.
class EnvelopePanel extends StatelessWidget {
  const EnvelopePanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
    child: ColoredBox(
      color: brandTeal,
      child: CustomPaint(
        painter: const _FlapPainter(),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class _FlapPainter extends CustomPainter {
  const _FlapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final flap = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.44, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.34,
        size.width * 0.56,
        size.height * 0.42,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      flap,
      Paint()..color = brandDeepTeal.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_FlapPainter old) => false;
}

/// The lower part of the opening screen: paper with a pointed flap.
class FlapClipper extends CustomClipper<Path> {
  const FlapClipper();

  static const depth = 56.0;

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width * 0.44, depth * 0.88)
    ..quadraticBezierTo(
      size.width * 0.5,
      depth * 1.12,
      size.width * 0.56,
      depth * 0.88,
    )
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(FlapClipper old) => false;
}

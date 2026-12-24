import 'dart:io';

import 'package:flutter/material.dart';

import 'theme.dart';

/// Shows the photo with a moving line while its text is read.
class ReadingView extends StatefulWidget {
  const ReadingView({super.key, required this.photoPath});

  final String photoPath;

  @override
  State<ReadingView> createState() => _ReadingViewState();
}

class _ReadingViewState extends State<ReadingView>
    with SingleTickerProviderStateMixin {
  late final _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _line.value = 0.5;
    } else {
      _line.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 400),
                child: AspectRatio(
                  aspectRatio: 0.72,
                  child: ClipRRect(
                    borderRadius: cardRadius,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        Image.file(
                          File(widget.photoPath),
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          cacheWidth: 720,
                          excludeFromSemantics: true,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                        CustomPaint(painter: _LinePainter(_line)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Semantics(
              liveRegion: true,
              child: Text(
                'Reading your letter',
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 4),
            const Text('This happens on your phone.'),
          ],
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.position) : super(repaint: position);

  final Animation<double> position;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * (0.04 + 0.92 * position.value);
    final glow = Rect.fromLTRB(0, y - 40, size.width, y + 40);
    canvas
      ..drawRect(
        glow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              brandAmber.withValues(alpha: 0),
              brandAmber.withValues(alpha: 0.35),
              brandAmber.withValues(alpha: 0),
            ],
          ).createShader(glow),
      )
      ..drawRect(
        Rect.fromLTRB(0, y - 1.5, size.width, y + 1.5),
        Paint()..color = brandAmber,
      );
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.position != position;
}

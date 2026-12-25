import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Shows the part of the photo a value was read from, so it can be checked.
class PhotoCrop extends StatelessWidget {
  const PhotoCrop({super.key, required this.photo, required this.box});

  final ui.Image photo;
  final Rect box;

  @override
  Widget build(BuildContext context) {
    final whole = Rect.fromLTWH(
      0,
      0,
      photo.width.toDouble(),
      photo.height.toDouble(),
    );
    final area = box.inflate(box.height * 0.6).intersect(whole);
    if (area.isEmpty) return const SizedBox.shrink();
    return Semantics(
      label: 'This part of your letter',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 120),
          child: AspectRatio(
            aspectRatio: math.max(area.width / area.height, 1),
            child: CustomPaint(painter: _CropPainter(photo, area)),
          ),
        ),
      ),
    );
  }
}

class _CropPainter extends CustomPainter {
  const _CropPainter(this.photo, this.area);

  final ui.Image photo;
  final Rect area;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
    photo,
    area,
    Offset.zero & size,
    Paint()..filterQuality = FilterQuality.medium,
  );

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.photo != photo || old.area != area;
}

/// The whole letter, which can be zoomed.
class PhotoScreen extends StatelessWidget {
  const PhotoScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: const Text('Your letter'),
    ),
    body: InteractiveViewer(
      maxScale: 6,
      child: Center(child: Image.file(File(path))),
    ),
  );
}

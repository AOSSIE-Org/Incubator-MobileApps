import 'dart:math' as math;
import 'dart:ui';

/// A piece of text and where it is on the photo.
class TextLine {
  const TextLine(this.text, this.box);

  final String text;
  final Rect box;
}

/// The text of a photographed page.
class ScannedPage {
  const ScannedPage({required this.photoPath, required this.lines});

  final String photoPath;
  final List<TextLine> lines;
}

/// Joins pieces of text that are side by side into one row, top to bottom.
///
/// Bills often print a label on the left and its value far to the right. The
/// text recognition returns those as two pieces, but they belong together.
List<TextLine> joinRows(List<TextLine> lines) {
  final sorted = [...lines]
    ..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
  final rows = <List<TextLine>>[];
  for (final line in sorted) {
    if (rows.isNotEmpty && _sameRow(rows.last.first.box, line.box)) {
      rows.last.add(line);
    } else {
      rows.add([line]);
    }
  }
  return [
    for (final row in rows)
      () {
        row.sort((a, b) => a.box.left.compareTo(b.box.left));
        return TextLine(
          row.map((line) => line.text.trim()).join('  '),
          row.map((line) => line.box).reduce((a, b) => a.expandToInclude(b)),
        );
      }(),
  ];
}

bool _sameRow(Rect a, Rect b) {
  final shared = math.min(a.bottom, b.bottom) - math.max(a.top, b.top);
  final besideEachOther = a.right <= b.left || b.right <= a.left;
  return besideEachOther && shared > 0.5 * math.min(a.height, b.height);
}

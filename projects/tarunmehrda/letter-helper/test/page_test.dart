import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:letter_helper/scan/page.dart';

TextLine line(String text, double left, double top, {double width = 100}) =>
    TextLine(text, Rect.fromLTWH(left, top, width, 20));

void main() {
  test('joins a label with its value on the right', () {
    final rows = joinRows([
      line('Due date', 0, 0),
      line('Total', 0, 40),
      line('15/01/2027', 300, 3),
      line('Rs. 1,250', 300, 38),
    ]);
    expect(rows.map((r) => r.text), [
      'Due date  15/01/2027',
      'Total  Rs. 1,250',
    ]);
    expect(rows.first.box, const Rect.fromLTRB(0, 0, 400, 23));
  });

  test('keeps lines below each other apart, even when they touch', () {
    final rows = joinRows([line('One', 0, 0), line('Two', 0, 8)]);
    expect(rows.map((r) => r.text), ['One', 'Two']);
  });

  test('has no rows without text', () => expect(joinRows([]), isEmpty));
}

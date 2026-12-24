/// Words that say what a date or an amount means, with a weight.
///
/// Positive: it is what the reader must act on. Negative: it is something
/// else, such as the day the bill was printed.
library;

const dateLabels = <String, int>{
  'due date': 10,
  'due on': 10,
  'due by': 10,
  'due': 8,
  'pay by': 10,
  'payable by': 10,
  'payable on or before': 10,
  'pay before': 10,
  'last date': 10,
  'last day': 10,
  'deadline': 10,
  'on or before': 9,
  'no later than': 9,
  'not later than': 9,
  'before': 7,
  'submit by': 9,
  'reply by': 9,
  'respond by': 9,
  'expires on': 7,
  'expiry date': 7,
  'valid till': 6,
  'valid until': 6,
  'by': 5,
  'until': 4,
  'meeting on': 5,
  'appointment': 6,
  'देय तिथि': 10,
  'नियत तिथि': 10,
  'अंतिम तिथि': 10,
  'आखिरी तारीख': 10,
  'date': -3,
  'dated': -5,
  'bill date': -6,
  'invoice date': -6,
  'statement date': -6,
  'letter date': -6,
  'date of issue': -6,
  'issue date': -6,
  'issued on': -6,
  'printed on': -6,
  'date of birth': -10,
  'dob': -10,
  'from': -3,
  'to': -2,
  'period': -5,
  'billing period': -6,
  'paid on': -8,
  'received on': -8,
  'last payment': -8,
  'reading date': -6,
  'दिनांक': -3,
  'बिल तिथि': -6,
  'बिल दिनांक': -6,
};

const amountLabels = <String, int>{
  'total amount due': 12,
  'total amount payable': 12,
  'net amount payable': 12,
  'amount payable': 10,
  'net payable': 10,
  'total payable': 11,
  'payable amount': 10,
  'amount due': 10,
  'balance due': 10,
  'total due': 11,
  'amount to pay': 10,
  'please pay': 9,
  'grand total': 8,
  'bill amount': 7,
  'invoice total': 7,
  'total': 5,
  'amount': 3,
  'cost': 4,
  'costs': 4,
  'price': 3,
  'fee': 3,
  'fees': 3,
  'pay': 4,
  'payable before due date': 10,
  'payable by due date': 10,
  'देय राशि': 10,
  'कुल देय राशि': 12,
  'कुल राशि': 7,
  'कुल': 5,
  'after due date': -6,
  'payable after': -6,
  'due after': -6,
  'pay after': -6,
  'paid after': -6,
  'late fee': -6,
  'late payment': -6,
  'penalty': -6,
  'fine': -6,
  'previous balance': -5,
  'opening balance': -5,
  'last payment': -8,
  'payment received': -8,
  'amount paid': -8,
  'paid': -6,
  'discount': -6,
  'subtotal': -2,
  'sub total': -2,
  'tax': -4,
  'gst': -4,
  'cgst': -4,
  'sgst': -4,
  'rate': -4,
  'credit limit': -8,
  'minimum amount due': 4,
};

/// Finds the label that gives a value its meaning.
class Labels {
  Labels(Map<String, int> weights)
    : _patterns = [
        for (final MapEntry(key: label, value: weight) in weights.entries)
          (
            label,
            RegExp(
              '(?<![\\p{L}\\p{M}])${RegExp.escape(label)}(?![\\p{L}\\p{M}])',
              unicode: true,
            ),
            weight,
          ),
      ];

  static final dates = Labels(dateLabels);
  static final amounts = Labels(amountLabels);
  static final _gaps = RegExp(r'[\s:_|.-]+');

  final List<(String, RegExp, int)> _patterns;

  /// The weight of the label that belongs to a value.
  ///
  /// That is the last label before the value in the same row. If the row has
  /// none, the row above counts for half: some bills print labels as headings.
  int score({required String before, required String rowAbove}) =>
      _lastLabel(before) ?? (_lastLabel(rowAbove) ?? 0) ~/ 2;

  int? _lastLabel(String text) {
    final clean = text.toLowerCase().replaceAll(_gaps, ' ');
    if (clean.trim().isEmpty) return null;
    int? lastWeight;
    var lastEnd = -1;
    var lastStart = 0;
    for (final (label, pattern, weight) in _patterns) {
      if (!clean.contains(label)) continue; // Much faster than the pattern.
      final start = clean.lastIndexOf(pattern);
      if (start < 0) continue;
      final end = pattern.matchAsPrefix(clean, start)!.end;
      // "due date" and "after due date" end together: the longer one is right.
      if (end > lastEnd || (end == lastEnd && start < lastStart)) {
        lastWeight = weight;
        lastEnd = end;
        lastStart = start;
      }
    }
    return lastWeight;
  }
}

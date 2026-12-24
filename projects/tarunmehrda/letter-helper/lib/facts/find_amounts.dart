import 'facts.dart';
import 'find_dates.dart' show toWesternDigits;
import 'labels.dart';

const _currencies = <String, String>{
  '₹': 'INR', 'rs': 'INR', 'inr': 'INR', 'रु': 'INR', 'रुपये': 'INR', //
  r'us$': 'USD', r'$': 'USD', 'usd': 'USD',
  '€': 'EUR', 'eur': 'EUR',
  '£': 'GBP', 'gbp': 'GBP',
};

const _number = r'\d+(?:[.,]\d+)*';

final _money = RegExp(
  '(?:(?<![\\p{L}\\p{M}])(₹|rs|inr|रु|us\\\$|\\\$|usd|€|eur|£|gbp)\\.?\\s*'
  '|(?<![\\d.,/-]))($_number)(?![\\d/-]*\\d)'
  '(?:\\s*(€|eur|inr|usd|gbp|रुपये)(?![\\p{L}\\p{M}]))?',
  unicode: true,
  caseSensitive: false,
);

/// Finds every amount of money in [rows], the most likely one to pay first.
List<FoundAmount> findAmounts(List<String> rows) {
  final found = <FoundAmount>[];
  for (var row = 0; row < rows.length; row++) {
    final text = toWesternDigits(rows[row]);
    final above = row > 0 ? rows[row - 1] : '';
    for (final match in _money.allMatches(text)) {
      final symbol = (match[1] ?? match[3])?.toLowerCase();
      final minorUnits = parseMinorUnits(match[2]!);
      if (minorUnits == null || minorUnits == 0) continue;
      final score = Labels.amounts.score(
        before: text.substring(0, match.start),
        rowAbove: above,
      );
      // A bare number is only money if it is labelled and written like money.
      // Otherwise account numbers and quantities would be offered too.
      final looksLikeMoney = RegExp(r'[.,]\d{2,3}$').hasMatch(match[2]!);
      if (symbol == null && !(score > 0 && looksLikeMoney)) continue;
      found.add(
        FoundAmount(
          minorUnits: minorUnits,
          currency: symbol == null ? null : _currencies[symbol],
          row: row,
          score: score,
        ),
      );
    }
  }
  found.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : b.minorUnits.compareTo(a.minorUnits);
  });
  final seen = <(int, String?)>{};
  return found.where((f) => seen.add((f.minorUnits, f.currency))).toList();
}

/// Reads `1,25,000.50`, `1,250`, `1.250,00` or `1250.5` as paise or cents.
///
/// Null when the text is not a well-formed amount.
int? parseMinorUnits(String text) {
  final match = RegExp(
    r'^(\d+(?:[.,]\d{2,3})*?)(?:[.,](\d{1,2}))?$',
  ).firstMatch(text.trim());
  if (match == null) return null;
  final whole = match[1]!;
  final groups = whole.split(RegExp('[.,]'));
  if (groups.length > 1) {
    final separators = RegExp(
      '[.,]',
    ).allMatches(text).map((m) => m[0]).toList();
    final grouping = separators.take(groups.length - 1).toSet();
    final decimal = match[2] == null ? null : separators.last;
    if (grouping.length > 1 || grouping.contains(decimal)) return null;
    if (groups.first.length > 3 || groups.last.length != 3) return null;
  }
  final digits = groups.join();
  if (digits.length > 12) return null;
  return int.parse(digits) * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
}

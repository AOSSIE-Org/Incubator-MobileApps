import 'facts.dart';
import 'labels.dart';

const _months = <String, int>{
  'jan': 1, 'january': 1, 'जनवरी': 1, //
  'feb': 2, 'february': 2, 'फरवरी': 2, 'फ़रवरी': 2,
  'mar': 3, 'march': 3, 'मार्च': 3,
  'apr': 4, 'april': 4, 'अप्रैल': 4,
  'may': 5, 'मई': 5,
  'jun': 6, 'june': 6, 'जून': 6,
  'jul': 7, 'july': 7, 'जुलाई': 7,
  'aug': 8, 'august': 8, 'अगस्त': 8,
  'sep': 9, 'sept': 9, 'september': 9, 'सितंबर': 9, 'सितम्बर': 9,
  'oct': 10, 'october': 10, 'अक्टूबर': 10, 'अक्तूबर': 10,
  'nov': 11, 'november': 11, 'नवंबर': 11, 'नवम्बर': 11,
  'dec': 12, 'december': 12, 'दिसंबर': 12, 'दिसम्बर': 12,
};

// The longest names come first, so that "june" is not read as "jun".
final _monthNames =
    (_months.keys.toList()..sort((a, b) => b.length.compareTo(a.length))).join(
      '|',
    );

const _start = r'(?<![\p{L}\p{M}\d/.,-])';
const _end = r'(?![\p{L}\p{M}\d]|[/.,-]\d)';

RegExp _pattern(String source) =>
    RegExp('$_start$source$_end', unicode: true, caseSensitive: false);

final _yearFirst = _pattern(r'(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})');
final _numbers = _pattern(
  r'(\d{1,2})\s?([-/.])\s?(\d{1,2})\s?\2\s?(\d{4}|\d{2})',
);
final _dayMonth = _pattern(
  '(\\d{1,2})(?:st|nd|rd|th)?[\\s.,-]*(?:of\\s+)?($_monthNames)'
  "(?:[\\s.,'-]*(\\d{4}|\\d{2}(?!\\s*(?::|am|pm))))?",
);
final _monthDay = _pattern(
  '($_monthNames)[\\s.]*(\\d{1,2})(?:st|nd|rd|th)?(?:[\\s,]+(\\d{4}))?',
);

/// Finds every date in [rows], the most likely due date first.
List<FoundDate> findDates(List<String> rows, {required DateTime today}) {
  final found = <FoundDate>[];
  final order = _orderIn(rows);
  for (var row = 0; row < rows.length; row++) {
    final text = toWesternDigits(rows[row]);
    final above = row > 0 ? rows[row - 1] : '';
    final taken = <(int, int)>[];

    void add(Match match, DateTime? date, [DateDoubt doubt = DateDoubt.none]) {
      final overlaps = taken.any((t) => match.start < t.$2 && match.end > t.$1);
      if (date == null || overlaps) return;
      taken.add((match.start, match.end));
      found.add(
        FoundDate(
          date: date,
          row: row,
          score: Labels.dates.score(
            before: text.substring(0, match.start),
            rowAbove: above,
          ),
          doubt: doubt,
        ),
      );
    }

    void addNamed(Match match, String day, String month, String? year) {
      final monthNumber = _months[month.toLowerCase()]!;
      if (year != null) {
        add(match, _date(_fullYear(year), monthNumber, int.parse(day)));
      } else {
        add(
          match,
          _nextDate(today, monthNumber, int.parse(day)),
          DateDoubt.yearMissing,
        );
      }
    }

    for (final m in _yearFirst.allMatches(text)) {
      add(m, _date(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!)));
    }
    for (final m in _numbers.allMatches(text)) {
      final first = int.parse(m[1]!);
      final second = int.parse(m[3]!);
      final year = _fullYear(m[4]!);
      final dayFirst = _date(year, second, first);
      final monthFirst = _date(year, first, second);
      final unclear =
          order == null &&
          dayFirst != null &&
          monthFirst != null &&
          first != second;
      add(
        m,
        // Day first, as in most of the world, unless the letter shows otherwise.
        order == _Order.monthFirst
            ? monthFirst ?? dayFirst
            : dayFirst ?? monthFirst,
        unclear ? DateDoubt.dayMonthOrder : DateDoubt.none,
      );
    }
    for (final m in _dayMonth.allMatches(text)) {
      addNamed(m, m[1]!, m[2]!, m[3]);
    }
    for (final m in _monthDay.allMatches(text)) {
      addNamed(m, m[2]!, m[1]!, m[3]);
    }
  }
  found.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : a.row.compareTo(b.row);
  });
  final seen = <DateTime>{};
  return found.where((f) => seen.add(f.date)).toList();
}

enum _Order { dayFirst, monthFirst }

/// The order this letter writes its dates in. `20/12/2026` can only be day
/// first, which also settles `08/01/2027` in the same letter. Null when no date
/// shows the order, or when dates disagree.
_Order? _orderIn(List<String> rows) {
  final orders = <_Order>{};
  for (final row in rows) {
    for (final m in _numbers.allMatches(toWesternDigits(row))) {
      final first = int.parse(m[1]!);
      final second = int.parse(m[3]!);
      final year = _fullYear(m[4]!);
      final dayFirst = _date(year, second, first) != null;
      final monthFirst = _date(year, first, second) != null;
      if (dayFirst && !monthFirst) orders.add(_Order.dayFirst);
      if (monthFirst && !dayFirst) orders.add(_Order.monthFirst);
    }
  }
  return orders.length == 1 ? orders.first : null;
}

/// Hindi letters may use Devanagari digits.
String toWesternDigits(String text) => text.replaceAllMapped(
  RegExp('[०-९]'),
  (m) => '${m[0]!.codeUnitAt(0) - '०'.codeUnitAt(0)}',
);

int _fullYear(String year) =>
    year.length == 2 ? 2000 + int.parse(year) : int.parse(year);

/// Null when there is no such day, for example 31 April.
DateTime? _date(int year, int month, int day) {
  if (year < 1900 || year > 2199) return null;
  final date = DateTime(year, month, day);
  return date.month == month && date.day == day ? date : null;
}

DateTime? _nextDate(DateTime today, int month, int day) {
  final start = DateTime(today.year, today.month, today.day);
  // 29 February may be up to eight years away.
  for (var year = today.year; year <= today.year + 8; year++) {
    final date = _date(year, month, day);
    if (date != null && !date.isBefore(start)) return date;
  }
  return null;
}

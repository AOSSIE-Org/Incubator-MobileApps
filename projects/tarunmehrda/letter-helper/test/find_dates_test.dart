import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:letter_helper/facts/facts.dart';
import 'package:letter_helper/facts/find_dates.dart';

final today = DateTime(2026, 12, 24);

List<FoundDate> find(List<String> rows) => findDates(rows, today: today);

void main() {
  group('reads the way dates are written', () {
    const january15 = {
      'Due date: 15/01/2027',
      'Due date: 15-01-2027',
      'Due date: 15.01.27',
      'Due date: 15 / 01 / 2027',
      'Due date: 2027-01-15',
      'Due date: 01/15/2027',
      'Due date: 15 Jan 2027',
      'Due date: 15-Jan-2027',
      'Due date: 15JAN2027',
      'Due date: 15th January, 2027',
      'Due date: 15th of January 2027',
      'Due date: January 15, 2027',
      "Due date: 15 Jan '27",
      'Due date: Jan. 15th 2027.',
      'देय तिथि: 15 जनवरी 2027',
      'देय तिथि: १५/०१/२०२७',
    };
    for (final text in january15) {
      test(text, () {
        final dates = find([text]);
        expect(dates.map((d) => d.date), [DateTime(2027, 1, 15)]);
        expect(dates.single.score, 10);
        expect(dates.single.doubt, DateDoubt.none);
      });
    }
  });

  test('ignores numbers that are not dates', () {
    expect(
      find([
        'Phone 98765-43210',
        'Due 31/04/2027',
        'Due 45/13/2027',
        'Amount 1,250.00',
        'Version 1.2.3.4',
        'Account 12-34-5678901',
        'You may pay at 3 counters',
        'Decision 5',
      ]),
      isEmpty,
    );
  });

  test('flags a date whose day and month could be swapped', () {
    final date = find(['Pay by 03/04/2027']).single;
    expect(date.date, DateTime(2027, 4, 3));
    expect(date.doubt, DateDoubt.dayMonthOrder);
    expect(find(['Pay by 04/04/2027']).single.doubt, DateDoubt.none);
  });

  test('other dates in the letter show the order of day and month', () {
    final dayFirst = find(['Bill date 20/12/2026', 'Due date 08/01/2027']);
    expect(dayFirst.first.date, DateTime(2027, 1, 8));
    expect(dayFirst.first.doubt, DateDoubt.none);

    final monthFirst = find(['Bill date 12/20/2026', 'Due date 01/08/2027']);
    expect(monthFirst.first.date, DateTime(2027, 1, 8));
    expect(monthFirst.first.doubt, DateDoubt.none);

    final both = find(['20/12/2026 12/20/2026', 'Due date 08/01/2027']);
    expect(both.first.date, DateTime(2027, 1, 8));
    expect(both.first.doubt, DateDoubt.dayMonthOrder);
  });

  test('assumes the next such day when the year is missing', () {
    expect(find(['Pay by 15 January']).single.date, DateTime(2027, 1, 15));
    expect(find(['Pay by 30 December']).single.date, DateTime(2026, 12, 30));
    expect(find(['Pay by 24 December']).single.date, today);
    expect(find(['Pay by 29 February']).single.date, DateTime(2028, 2, 29));
    expect(find(['Pay by 15 January']).single.doubt, DateDoubt.yearMissing);
  });

  test('does not take a time for a year', () {
    expect(find(['Meeting on 15 January 10:30']).single.date.year, 2027);
    expect(find(['Meeting on 15 January 11 am']).single.date.year, 2027);
  });

  test('puts the due date before other dates', () {
    final dates = find([
      'Bill date: 01/12/2026   Due date: 15/12/2026',
      'Billing period 01/11/2026 to 30/11/2026',
      'Last payment received on 05/11/2026',
    ]);
    expect(dates.first.date, DateTime(2026, 12, 15));
    expect(dates.where((d) => d.score > 0), hasLength(1));
  });

  test('reads a label printed above the date', () {
    final dates = find(['Due date', '15/01/2027']);
    expect(dates.single.score, 5);
  });

  test('suggests nothing when no words point to a date', () {
    final dates = find(['Delhi, 20/12/2026', 'Dear parents,']);
    expect(dates.single.score, 0);
    expect(LetterFacts(dates: dates, amounts: const []).dueDate, isNull);
  });

  test('lists a repeated date once, with its best label', () {
    final dates = find(['Date 15/01/2027', 'Pay by 15/01/2027']);
    expect(dates.single.score, 10);
  });

  test('property: any written date is read back', () {
    final random = Random(1);
    const names = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July', //
      'August', 'September', 'October', 'November', 'December',
    ];
    for (var i = 0; i < 2000; i++) {
      final date = DateTime(
        2000 + random.nextInt(99),
        1,
        1 + random.nextInt(365),
      );
      final d = '${date.day}'.padLeft(2, '0');
      final m = '${date.month}'.padLeft(2, '0');
      final name = names[date.month - 1];
      for (final text in [
        '$d/$m/${date.year}',
        '${date.year}-$m-$d',
        '${date.day} $name ${date.year}',
        '${name.substring(0, 3)} ${date.day}, ${date.year}',
      ]) {
        expect(find(['Due $text']).single.date, date, reason: text);
      }
    }
  });

  test('property: random text never crashes it', () {
    final random = Random(2);
    const characters = '0123456789/-., :janfebmar₹१५तिथि\'"()';
    for (var i = 0; i < 3000; i++) {
      final text = [
        for (var n = 0; n < 40; n++)
          characters[random.nextInt(characters.length)],
      ].join();
      for (final found in find([text, text])) {
        expect(found.date.year, inInclusiveRange(1900, 2199));
      }
    }
  });

  test('finds the due date when a card bill has its labels above', () {
    final found = find([
      'Statement date 14 Dec 2026',
      'Payment Due Date Total Amount Due Minimum Amount Due',
      '03 Jan 2027 Rs. 18,450.75 Rs. 922.54',
      '02 Dec 2026 Grocery store 2,310.00',
    ]);
    expect(found.first.date, DateTime(2027, 1, 3));
    expect(found.first.score, greaterThan(0));
  });
}

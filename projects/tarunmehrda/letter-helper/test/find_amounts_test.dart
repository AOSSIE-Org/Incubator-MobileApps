import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:letter_helper/facts/find_amounts.dart';
import 'package:letter_helper/facts/find_facts.dart';

void main() {
  test('reads the way amounts are written', () {
    const amounts = {
      '1250': 125000,
      '1,250': 125000,
      '1,250.00': 125000,
      '1.250,00': 125000,
      '1,25,000.50': 12500050,
      '1,234,567.89': 123456789,
      '99.5': 9950,
      '0.05': 5,
    };
    amounts.forEach((text, minorUnits) {
      expect(parseMinorUnits(text), minorUnits, reason: text);
    });
  });

  test('rejects what is not an amount', () {
    for (final text in [
      '', 'abc', '15.01.2027', '15.01.27', '1234,567', //
      '1.2.3.4', '1,250,00', '1234567890123',
    ]) {
      expect(parseMinorUnits(text), isNull, reason: text);
    }
  });

  test('reads the currency before or after the number', () {
    const currencies = {
      'Total ₹1,250.00': 'INR',
      'Total Rs. 1,250': 'INR',
      'Total Rs.1250/-': 'INR',
      'Total INR 1250': 'INR',
      'कुल देय राशि रु. १,२५०': 'INR',
      r'Total $1,250.00': 'USD',
      'Total 1.250,00 €': 'EUR',
      'Total £1,250.00': 'GBP',
      'Total 1,250.00': null,
    };
    currencies.forEach((text, currency) {
      final amount = findAmounts([text]).single;
      expect(amount.minorUnits, 125000, reason: text);
      expect(amount.currency, currency, reason: text);
      expect(amount.score, greaterThan(0), reason: text);
    });
  });

  test('ignores dates, phone numbers and account numbers', () {
    expect(
      findAmounts([
        'Pay by 15/01/2027',
        'Total by 15.01.2027',
        'Pay at 98765 43210',
        'Consumer no. 100200300',
        'Total units 120',
        'Orders 5',
      ]),
      isEmpty,
    );
  });

  test('puts the amount to pay first', () {
    final amounts = findAmounts([
      'Previous balance Rs. 9,000.00',
      'Energy charges Rs. 1,100.00',
      'GST Rs. 150.00',
      'Total amount due Rs. 1,250.00',
      'Late fee Rs. 50.00',
      'Amount payable after due date Rs. 1,300.00',
    ]);
    expect(amounts.first.minorUnits, 125000);
    expect(amounts.first.row, 3);
    expect(
      amounts.singleWhere((a) => a.minorUnits == 130000).score,
      isNegative,
    );
  });

  test('suggests nothing when no words point to an amount', () {
    final facts = findFacts(['Tea Rs. 20'], today: DateTime(2026));
    expect(facts.amounts, hasLength(1));
    expect(facts.amount, isNull);
  });

  test('property: any formatted amount is read back', () {
    final random = Random(3);
    for (var i = 0; i < 3000; i++) {
      final minorUnits = 1 + random.nextInt(1 << 31);
      final whole = '${minorUnits ~/ 100}';
      final cents = '${minorUnits % 100}'.padLeft(2, '0');
      final western = whole.replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+$)'),
        (_) => ',',
      );
      final indian = whole.replaceAllMapped(
        RegExp(r'\B(?=(\d{2})*\d{3}$)'),
        (_) => ',',
      );
      for (final text in [whole, western, indian]) {
        expect(
          findAmounts(['Total ₹$text.$cents']).single.minorUnits,
          minorUnits,
          reason: text,
        );
      }
    }
  });

  // Tesseract's English data does not know the ₹ sign and leaves it out.
  test('finds the cost in a sentence without a currency', () {
    final found = findAmounts([
      'The science trip is on 5 February 2027. The cost is 2,350 for each',
    ]);
    expect(found.single.minorUnits, 235000);
    expect(found.single.currency, isNull);
    expect(found.single.score, greaterThan(0));
  });

  test('does not prefer the higher price for paying late', () {
    for (final late in ['payable after', 'due after', 'to pay after']) {
      final found = findAmounts([
        'Amount payable by 24-Dec-26 Rs 589.82',
        'Amount $late 24-Dec-26 Rs 689.82',
      ]);
      expect(found.first.minorUnits, 58982, reason: late);
      expect(found.last.score, lessThan(0), reason: late);
    }
  });

  test('prefers the total when a card bill has its labels above', () {
    final found = findAmounts([
      'Payment Due Date Total Amount Due Minimum Amount Due',
      '03 Jan 2027 Rs. 18,450.75 Rs. 922.54',
      'Credit limit Rs. 1,50,000.00',
    ]);
    expect(found.first.minorUnits, 1845075);
  });
}

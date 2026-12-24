import 'package:flutter_test/flutter_test.dart';
import 'package:letter_helper/data/letter.dart';
import 'package:letter_helper/ui/format.dart';

void main() {
  test('writes amounts the local way', () {
    expect(formatAmount(12500050, 'INR'), '₹1,25,000.50');
    expect(formatAmount(12500000, 'INR'), '₹1,25,000');
    expect(formatAmount(12500050, 'USD'), r'$125,000.50');
    expect(formatAmount(5, 'EUR'), '€0.05');
  });

  test('says how urgent a letter is', () {
    final lateEvening = DateTime(2026, 12, 24, 23, 59);
    String due(int day) => dueText(DateTime(2026, 12, day), lateEvening);
    expect(due(24), 'Due today');
    expect(due(25), 'Due tomorrow');
    expect(due(27), 'Due in 3 days');
    expect(due(23), 'Overdue since yesterday');
    expect(due(20), 'Overdue by 4 days');
  });

  test('names the reminder choices', () {
    expect([0, 1, 7].map(reminderChoiceText), [
      'On the day',
      '1 day before',
      '7 days before',
    ]);
  });

  test('puts the amount and date in the reminder', () {
    final due = DateTime(2027, 1, 15);
    expect(
      reminderText(
        Letter(title: '', photoPath: '', due: due, amountMinor: 125000),
      ),
      '₹1,250 · Due 15 Jan 2027',
    );
    expect(
      reminderText(Letter(title: '', photoPath: '', due: due)),
      'Due 15 Jan 2027',
    );
  });
}

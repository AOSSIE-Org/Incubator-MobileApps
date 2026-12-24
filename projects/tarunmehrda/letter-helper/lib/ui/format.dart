import 'package:intl/intl.dart';

import '../data/letter.dart';

const currencySymbols = {'INR': '₹', 'USD': r'$', 'EUR': '€', 'GBP': '£'};

String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

String formatWeekday(DateTime date) => DateFormat('EEEE').format(date);

String formatTime(DateTime time) => DateFormat('h:mm a').format(time);

String formatAmount(int minorUnits, String currency) => NumberFormat.currency(
  locale: currency == 'INR' ? 'en_IN' : 'en_US',
  symbol: currencySymbols[currency] ?? '$currency ',
  decimalDigits: minorUnits % 100 == 0 ? 0 : 2,
).format(minorUnits / 100);

/// Whole days from [today] to [date], whatever the clock says.
int daysUntil(DateTime date, DateTime today) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

String dueText(DateTime due, DateTime today) => switch (daysUntil(due, today)) {
  0 => 'Due today',
  1 => 'Due tomorrow',
  -1 => 'Overdue since yesterday',
  < 0 && final days => 'Overdue by ${-days} days',
  final days => 'Due in $days days',
};

String reminderChoiceText(int daysBefore) => switch (daysBefore) {
  0 => 'On the day',
  1 => '1 day before',
  _ => '$daysBefore days before',
};

String reminderText(Letter letter) {
  final due = 'Due ${formatDate(letter.due!)}';
  final amount = letter.amountMinor;
  return amount == null
      ? due
      : '${formatAmount(amount, letter.currency)} · $due';
}

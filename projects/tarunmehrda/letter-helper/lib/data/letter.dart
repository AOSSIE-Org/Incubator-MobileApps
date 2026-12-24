import '../config.dart';

/// A letter the user has checked and saved.
class Letter {
  const Letter({
    this.id,
    required this.title,
    required this.photoPath,
    this.due,
    this.amountMinor,
    this.currency = defaultCurrency,
    this.remindDaysBefore,
    this.done = false,
  });

  final int? id;
  final String title;
  final String photoPath;

  /// The day something must be done, without a time.
  final DateTime? due;

  /// The amount to pay, in paise or cents.
  final int? amountMinor;
  final String currency;

  /// Null when the user wants no reminder.
  final int? remindDaysBefore;
  final bool done;

  DateTime? get reminderTime => switch ((due, remindDaysBefore)) {
    (final due?, final days?) => reminderTimeFor(due, days),
    _ => null,
  };

  Letter withId(int id) => _copy(id: id);
  Letter withDone(bool done) => _copy(done: done);

  Letter _copy({int? id, bool? done}) => Letter(
    id: id ?? this.id,
    title: title,
    photoPath: photoPath,
    due: due,
    amountMinor: amountMinor,
    currency: currency,
    remindDaysBefore: remindDaysBefore,
    done: done ?? this.done,
  );
}

DateTime reminderTimeFor(DateTime due, int daysBefore) =>
    DateTime(due.year, due.month, due.day - daysBefore, reminderHour);

/// Why a date needs an extra look.
enum DateDoubt {
  none,

  /// `03/04/2027` can be 3 April or 4 March.
  dayMonthOrder,

  /// The letter gives no year, so the next such day was assumed.
  yearMissing,
}

class FoundDate {
  const FoundDate({
    required this.date,
    required this.row,
    required this.score,
    this.doubt = DateDoubt.none,
  });

  final DateTime date;

  /// Index of the row of text the date was found in.
  final int row;

  /// How much the words around the date suggest it is the due date.
  final int score;
  final DateDoubt doubt;
}

class FoundAmount {
  const FoundAmount({
    required this.minorUnits,
    required this.currency,
    required this.row,
    required this.score,
  });

  /// The amount in paise or cents.
  final int minorUnits;

  /// Null when the letter shows no currency next to the number.
  final String? currency;
  final int row;
  final int score;
}

/// The dates and amounts of a letter, the most likely ones first.
class LetterFacts {
  const LetterFacts({required this.dates, required this.amounts});

  final List<FoundDate> dates;
  final List<FoundAmount> amounts;

  /// Only suggested when the words around it say so. Guessing here would be
  /// worse than leaving the choice to the user.
  FoundDate? get dueDate =>
      dates.isNotEmpty && dates.first.score > 0 ? dates.first : null;

  FoundAmount? get amount =>
      amounts.isNotEmpty && amounts.first.score > 0 ? amounts.first : null;
}

import 'facts.dart';
import 'find_amounts.dart';
import 'find_dates.dart';

/// Reads the facts of a letter from its rows of text.
LetterFacts findFacts(List<String> rows, {required DateTime today}) =>
    LetterFacts(
      dates: findDates(rows, today: today),
      amounts: findAmounts(rows),
    );

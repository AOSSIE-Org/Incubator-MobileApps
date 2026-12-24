/// Values someone may want to change, in one place.
library;

/// Each language needs a `<code>.traineddata` file in `assets/tessdata/`.
const ocrLanguages = ['eng', 'hin'];

/// The languages a letter is read in, one attempt after the other. The next
/// attempt is only made when the text is less clear than [ocrGoodConfidence].
/// Always reading with all languages mixes Hindi letters into English words.
const ocrAttempts = ['eng', 'eng+hin'];

/// From 0 to 100.
const ocrGoodConfidence = 85;

/// Longest side, in pixels, of the photo that is read and stored.
const maxPhotoSide = 2400;
const photoJpegQuality = 85;

/// The currency used when a letter shows an amount without one.
const defaultCurrency = 'INR';
const supportedCurrencies = ['INR', 'USD', 'EUR', 'GBP'];

/// How many days before the due date a reminder can be set.
const reminderDayChoices = [0, 1, 2, 7];
const defaultReminderDays = 2;

/// A letter due within this many days is marked as due soon.
const soonDays = 3;

/// The time of day reminders arrive.
const reminderHour = 9;

/// At most this many other dates or amounts are offered for a letter.
const maxAlternatives = 4;

/// How long the opening screen stays, at least.
const splashDuration = Duration(milliseconds: 1200);

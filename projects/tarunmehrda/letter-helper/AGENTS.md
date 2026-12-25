# AGENTS.md: Letter Helper

A Flutter app for Android. The user photographs a bill or letter, checks the due date and amount that were read from it, and gets a reminder.

## Commands

```bash
flutter pub get
flutter test --coverage
flutter analyze
flutter run
flutter build apk --release --split-per-abi
```

## Structure

| Path | What it does |
|---|---|
| `lib/config.dart` | Every value someone may want to change |
| `lib/scan/` | Gets a photo, reads it, joins the text into rows |
| `lib/facts/` | Finds dates and amounts in rows of text. Plain Dart, no Flutter |
| `lib/data/` | The saved letters (SQLite) |
| `lib/reminders/` | Notifications |
| `lib/ui/` | Screens |
| `lib/services.dart` | Connects the screens to the phone; tests pass in fakes |
| `android/.../LetterScanner.kt` | Tesseract: text lines and their positions |

## Rules that must not be broken

- **Nothing is saved before the user has confirmed it.** A wrong due date is worse than none.
- **Do not guess.** Suggest a date or amount only when the words around it support it. Otherwise list it as an alternative.
- **Letters never leave the phone.** Do not add the `INTERNET` permission. A feature that needs it must be optional, off by default and discussed first.
- Money is stored in paise or cents, as a whole number. Never as a decimal.
- No Google Play Services or Firebase, so that F-Droid can accept the app.
- Every fix to `lib/facts/` starts with a failing test that uses the text of a real letter, with private details replaced.
- Every prompt and response goes in `prompts/`, numbered in order. Never renumber or rewrite them.
- `CAA.md` is signed by the contributor only, never by an agent.

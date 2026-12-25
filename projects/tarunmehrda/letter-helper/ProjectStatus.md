# Project status

Checked on 24 December 2026 against AOSSIE's [project requirements](https://github.com/AOSSIE-Org/Incubator-MobileApps). Requirements marked "mature only" do not apply to a project in the incubator and are left out.

| ID | Status | Evidence |
|---|---|---|
| BRAND-01 to BRAND-06 | Met | [`brand/`](brand/), [`brand/Brand.md`](brand/Brand.md) |
| REPO-01 README without TODOs | Met | [`README.md`](README.md) |
| REPO-02 No broken links | Met for local files | Check again after publishing |
| REPO-03 Logo in the README | Met | [`README.md`](README.md) |
| REPO-04 Build, run and test steps | Met | [`README.md`](README.md) |
| REPO-05 Discord | Not applicable | The project has no channel of its own |
| REPO-06 `AGENTS.md` | Met | [`AGENTS.md`](AGENTS.md) |
| CODE-01 Named values | Met | [`lib/config.dart`](lib/config.dart) |
| CODE-02 No warnings | Met | `flutter analyze` finds nothing; the release build prints no compiler warnings |
| TEST-01, TEST-02 Tests exist | Met | [`test/`](test/) |
| TEST-04 More than 90% covered | Met for Dart: 91.4% | `flutter test --coverage`. The Kotlin scanner has no automated tests; it was tried on an emulator, see below |
| TEST-05 Tests that can fail | Needs a person | A reviewer should confirm |
| AUDIT-01, AUDIT-02 Peer audit | Not met, needs a person | |
| SEC-01 to SEC-03 Security review | Not met | |
| MOB-01 AOSSIE logo on the splash screen | Met | [`lib/ui/splash_screen.dart`](lib/ui/splash_screen.dart) |
| LAUNCH-01 to LAUNCH-11 | Not met | Only a [test version](https://github.com/tarunmehrda/Incubator-MobileApps/releases/tag/letter-helper-v0.1.0) can be downloaded |

## Still needed before submitting

- The contributor reads and signs [`CAA.md`](CAA.md).
- The [demo video](https://www.youtube.com/watch?v=51DOwvnDBWQ) does not follow AOSSIE's video guide yet: it has no intro, closing card or subtitles, and is not 1920×1080.
- A signing key for release builds. They are signed with the debug key now.

## Tried on an emulator

All of these gave the right date and amount. The letters are made up.

- An electricity bill: normal, dark, blurry, tilted by 9 degrees, photographed at an angle, sideways and upside down
- A credit card bill with its labels above the values
- A mobile bill with a higher price for paying late
- A letter from a school, and a water bill in Hindi

A photo without any text gives no date and no amount. Reminders also arrive after a restart, without opening the app.

## Tried on a phone

The contributor installed the release build on an Android phone and reports that all letters were read correctly.

## Known problems

- Tesseract's English data does not know the ₹ sign. The amount is found, but the user is told that no currency was read.
- In a very dark photo, some letters next to the date and the amount are misread.

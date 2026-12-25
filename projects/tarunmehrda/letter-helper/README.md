<!-- Don't delete it -->
<div name="readme-top"></div>

<div align="center">
  <img alt="AOSSIE" src="brand/aossie-logo.svg" width="150">&nbsp;&nbsp;&nbsp;&nbsp;
  <img alt="Letter Helper" src="brand/logo.svg" width="120">
</div>

&nbsp;

<!-- Organization/Project Social Handles -->
<p align="center">
<!-- Telegram -->
<a href="https://t.me/+bMWGzaMTMa8xN2Ex">
<img src="https://img.shields.io/badge/Telegram-black?style=flat&logo=telegram&logoColor=white&logoSize=auto&color=24A1DE" alt="Telegram Badge"/></a>
&nbsp;&nbsp;
<!-- X (formerly Twitter) -->
<a href="https://x.com/aossie_org">
<img src="https://img.shields.io/twitter/follow/aossie_org" alt="X (formerly Twitter) Badge"/></a>
&nbsp;&nbsp;
<!-- Discord -->
<a href="https://discord.gg/hjUhu33uAn">
<img src="https://img.shields.io/discord/1022871757289422898?style=flat&logo=discord&logoColor=white&logoSize=auto&label=Discord&labelColor=5865F2&color=57F287" alt="Discord Badge"/></a>
&nbsp;&nbsp;
<!-- LinkedIn -->
<a href="https://www.linkedin.com/company/aossie/">
  <img src="https://img.shields.io/badge/LinkedIn-black?style=flat&logo=LinkedIn&logoColor=white&logoSize=auto&color=0A66C2" alt="LinkedIn Badge"></a>
&nbsp;&nbsp;
<!-- Youtube -->
<a href="https://www.youtube.com/@AOSSIE-Org">
  <img src="https://img.shields.io/youtube/channel/subscribers/UCKVVLbawY7Gej_3o2WKsoiA?style=flat&logo=youtube&logoColor=white%20&logoSize=auto&labelColor=FF0000&color=FF0000" alt="Youtube Badge"></a>
</p>

---

<div align="center">
<h1>Letter Helper</h1>
</div>

Photograph a bill or an official letter. Letter Helper finds the due date and the amount, shows you where it read them, and reminds you in time.

Everything happens on your phone. The app has no account and no permission to use the internet.

|  |  |  |  |  |
|---|---|---|---|---|
| ![Your letters](screenshots/1-home.png) | ![Reading a letter](screenshots/2-reading.png) | ![Checking the due date](screenshots/3-check.png) | ![The reminder](screenshots/4-reminder.png) | ![Dark mode](screenshots/5-dark.png) |
| What is due, at a glance | Reads on the phone | You check every value | The reminder | Dark mode |

The letters in the pictures are made up.

**[Download the app for Android](https://github.com/tarunmehrda/Incubator-MobileApps/releases/tag/letter-helper-v0.1.0)** (test version, Android 7.0 or newer, 64-bit ARM phones)

**[Watch the demo video](https://www.youtube.com/watch?v=Xlr-Q2I9XaU)** (76 seconds with a computer voice and subtitles, recorded on an emulator, waiting times cut)

---

## 🚀 Features

- **Scan** a letter with the camera, or choose a photo. Photos that are dark, tilted, sideways or upside down work too.
- **Check** each value next to the piece of the photo it was read from. Nothing is saved until you confirm it.
- **Choose** another date or amount from the letter with one tap, or type it yourself.
- **Get a reminder** at 9 in the morning, on the day or 1, 2 or 7 days before.
- **Keep track** of what is late, coming up and finished, and how much is still to pay.
- Reads letters in **English and Hindi**. Has a light and a dark mode.

### Limits

- Android only for now. The app's own texts are in English only.
- One page per letter. Handwriting does not work.
- Reminders can arrive up to an hour late, because the app does not ask for permission to set exact alarms.
- Some phones, such as those from Xiaomi, stop apps from starting by themselves. There, allow "Autostart" for Letter Helper, or reminders may be missed after a restart.
- Tried by one person on one phone so far, and with made-up letters on an emulator.

---

## 💻 Tech Stack

| Part | Choice | Why |
|---|---|---|
| App | Flutter (Dart) | AOSSIE's preferred stack |
| Text recognition | [Tesseract](https://github.com/tesseract-ocr/tesseract) (C++), called from Kotlin | A neural network that works offline, reads Hindi and is free software |
| Dates and amounts | Own rules in Dart | Fast, can be tested, and never invents a value |
| Storage | SQLite | Letters stay on the phone |

---

## 🏗️ Architecture

```mermaid
flowchart LR
  P[Photo] --> S["LetterScanner (Kotlin)<br>straighten the photo, Tesseract"]
  S -->|lines and their positions| R["scan/page.dart<br>join lines into rows"]
  R --> F["facts/<br>find and rank dates and amounts"]
  F --> C["Check screen<br>the user confirms"]
  C --> D[(SQLite)]
  C --> N[Reminder]
```

A letter is read as English first. If hardly anything is readable, the app looks for the right way up. If the text is still unclear, it is read again as English and Hindi together.

## 🔄 User Flow

1. Tap **Scan a letter** and photograph the letter.
2. Compare the due date and the amount with the letter, and confirm or change them.
3. Choose when to be reminded, and save.
4. When the reminder comes, pay the bill and tick the letter off.

---

## 🍀 Getting Started

You need Flutter 3.41 or newer and the Android SDK.

```bash
flutter pub get
flutter run
```

Run all tests:

```bash
flutter test --coverage
```

Build an APK:

```bash
flutter build apk --release --split-per-abi
```

---

## ✅ Project Checklist

- [ ] **The mobile app**:
   - [x] has an _About_ page containing AOSSIE's logo and pointing to AOSSIE's social media accounts.
   - [x] is available for download as a [release](https://github.com/tarunmehrda/Incubator-MobileApps/releases/tag/letter-helper-v0.1.0).
   - [ ] is available in the relevant app stores.
- [x] **The AI/ML components**:
   - [x] The model is documented: Tesseract's `tessdata_fast` data for English and Hindi, see [CREDITS.md](CREDITS.md).
   - [x] No API keys and no online models are used.

[`ProjectStatus.md`](ProjectStatus.md) lists AOSSIE's requirements one by one.

## 🤖 How AI was used

This project is built with Claude Code, and the idea came from an AI suggestion too. The prompts and responses are in [`prompts/`](prompts/).

---

## 📍 License

GNU General Public License v3.0. Third-party material is listed in [CREDITS.md](CREDITS.md).

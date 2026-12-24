Got it: research what people who got in say on Reddit, use that to score as high as possible, and get the submission ready. I'll do the research while the new design is being tested.

All 18 screen tests pass on the new design. I'll build it for the emulator while searching.

The new app takes longer on its first start. I'll look at what's on screen now.

A big step up. One flaw: the teal panel should reach both edges on the empty screen. I'll fix that and soften the bright cyan circles, then view the scanning and check screens.

That's the empty screen done: full width, calmer colours. The app is slow to start only because it's a debug build. Now the scan flow.

The scanning screen with the moving line on the real bill looks great. Now the check screen, saving, and the filled list.

I'll generate the prompt log straight from the real conversation, word for word, with private paths masked. The release build is still running.

Some of my messages are missing from this log (for example the design plan). An incomplete log would break AOSSIE's rule, so I'll find out why.

The app itself didn't store some of my progress messages. I'll add back the important ones that I still have word for word, and say openly in the log that a few short ones are missing.

Writing to Google Drive (T:) is slow again. I'll check the build and system load.

The release build is done. I'll verify the privacy promise (no internet permission) in the real release file, then install it for the final screenshots.

My time limit cut the build off, so this was still the old version. I'll rebuild in the background without a limit, and finish the README meanwhile.

Built. Now install and check that the release app opens, with our splash screen and the AOSSIE logo.

Android refused the install because this build has a lower version number, so the old one is still there. I'll remove it first.

Scanning works in the release version too. Continuing with the Hindi and school letters.

Two saved and the third is read correctly. I'll finish it, then move the clock forward to record the reminder arriving and the list with an urgent letter.

The video is 230 seconds, mostly waiting. I'll shorten the idle moments, save the screenshots into the project, and run the final tests.

The demo is now a tidy 45 seconds. I'll add tests for the new pieces (the "cost" amount, the totals header, late letters), then run everything one last time.

The large-text test caught a real problem: with big fonts on a small phone, the photo menu gets cut off. That matters, since many people who need this app use large text. Fixing it:

The documents are updated. I'll check the final build and that its files match the project.

The build matches the project. The photo menu changed after my last look at the running app, so I'll start this exact version once more, and also check the short video.

I'll write a failing test first, then the fix.

The test failed before the fix and passes after it. Now the full test run and the final build.

All 76 tests pass. Now I'll re-record the demo with this exact version, from a clean install.

The app behaved fine; my script tapped before the freshly started emulator was ready. I'll make each step wait for the screen, and run it again.

Everything works in the final version: reading, saving, the reminder, the light and dark looks, and the photo menu. Now I'll make the final video and pictures, and update the prompt log.

The build copy holds nothing that isn't already in your project, so I'll remove my two temporary folders (6.6 GB) and do a last check of the project.

Windows safety rules stop me from deleting those folders, so I'll leave that to you with a one-line command. Last: add the final answer to the prompt log and note the key facts for next time.

The Letter Helper app is finished with a new design and ready to submit, but I haven't submitted it. That step needs your signature, and you should try the app on a real phone first.

## What works
I installed the final version on a test phone running on your PC. It read three made-up letters, two in English and one in Hindi. It got every date and amount right, saved them, and the reminder arrived.

- **New design:** there's an envelope look, calendar-style due dates, a total still to pay, a moving scan line and a dark mode.
- **Bugs fixed:**
  - The release version didn't start at all.
  - The photo menu got cut off with large text.
  - The amount on screen could still change while saving.
- **Tests:** all 76 pass.

**Not tested:** the camera, a real phone and real letters. One word in the Hindi bill's heading was also misread.

## Your files
They are in `[project folder]\submission`:
- `letter-helper.apk`: the app for your phone
- `letter-helper-demo.mp4`: a 42-second demo
- [pull-request.md](../submission/pull-request.md): the text for the submission

## The money
- Submitting this app pays nothing by itself. You're paid only if GSoC selects you and you pass both evaluations.
- For India, a large project paid [$3,000 in 2026](https://developers.google.com/open-source/gsoc/help/student-stipends). The 2027 amount may differ.
- Applications are open 15–30 March 2027, so you can't apply yet.
- If you meant Google Cloud Arcade points, those give gifts, not money.

## What gets people selected
Reddit blocks my search tool, so this comes from Google and from people who were selected:
- **Talk to the mentors early.** Google calls earlier contact [the most critical factor](https://developers.google.com/open-source/gsoc/faq).
- **Keep contributing.** One [AOSSIE 2026 contributor](https://github.com/DecodeX15/GSoC-2026-final-evaluation-report-AOSSIE) with a similar Flutter and AI app reports 27 merged pull requests.
- **Write the proposal yourself.** Google says AI-written ones may be rejected right away.

I added this to [your GSoC plan](../GSOC-2027-PLAN.md).

## What only you can do
1. Install the app and try 5–10 real letters. Tell me what it gets wrong. AOSSIE rejects projects that are "merely generated", so your own testing and ideas matter.
2. Upload the video to YouTube and send me the link.
3. Read [CAA.md](CAA.md), and sign it only if you agree. It gives AOSSIE the copyright.
4. Join [AOSSIE's Discord](https://discord.gg/hjUhu33uAn) and introduce yourself.

The pull request will be public and includes our prompts from this chat.

My temporary build folders use 6.6 GB on F:. A safety check stopped me from deleting them. Keep them if you want more changes soon, or remove them with:

```powershell
Remove-Item -Recurse -Force F:\letter-helper-build, F:\letter-helper-emulator
```

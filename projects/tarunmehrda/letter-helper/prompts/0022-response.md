I'll take that as "do the testing for me". I'll run every part of the phone test I can from here, and the submission stays on hold as you chose.

No phone is connected, so I'll use the test phone. While it starts, I'll make harder photos: dark, blurry, tilted, sideways, seen at an angle, plus two new kinds of bill.

There's now a second device. I'll check what it is before touching anything.

The test phone's own Android was still waking up. I'll press "Wait" there and continue with the camera.

The camera opens from the app. This simulated view has no letter in it, which is a useful test too: what happens when someone photographs something without text?

The camera photo reaches the app the right way up. Now the result, and the hard photos go onto the test phone.

With no text in the photo, the app doesn't make anything up. That's right. Now the hard photos.

The build was still running and slowed the test phone down, so that measurement doesn't count. I'll let the build finish first, then scan.

That's a real weakness: a person can easily read this dark photo, but the app read nothing. I'll measure the other photos before fixing anything.

Tilted photos and normal phone portraits are read correctly. Sideways seems to hang, so I'll check how long it takes.

The measuring version is ready. I'm now timing the scanner on the dark, blurry and turned photos to find the best fix.

Finding the right way up works very clearly: the correct direction scores about 90, the wrong ones below 50. Now the dark photo, which my second run had interrupted.

Blurry photos, photos taken at an angle, and both new kinds of bill read correctly. The dark photo is the slow one, so I'll look at it on its own.

While that builds, I'll check the two new kinds of bill: does the app pick the right date and amount from their text? On the credit card bill, the labels are *above* the values.

I can already see one likely mistake. On the mobile bill, "Amount payable **after** 24-Dec-26: Rs 689.82" is the late price, but the app may treat it like the normal one. Tests first:

Confirmed: a real mistake that many Indian bills would have caused. The app would have suggested the late price. The card bill works. Fixing the labels and checking the scanner at the same time:

Now the fixed scanner on all twelve photos, in two halves:

A bonus: the Hindi heading is now read perfectly ("नगर जल विभाग"). Before, the first word came out as "Be".

The build is slowed by the test phone running next to it. I'll let it finish undisturbed.

A very clear gap: nonsense scores 33 or less, real lines 87 or more. I'll check the dark and Hindi photos before choosing the limit.

All 79 tests pass. While the final version builds, I'll update the documents.

The final version is built. Now I'll record the full demo again with it, in the background.

Nothing is stuck; it had only just started, because the test phone was slow to boot. But the old test photos weren't removed in time, so I'll restart the recording cleanly.

The final version works from start to end, and the Hindi name is now right. Next, two checks at once: the video gets made on the PC while the test phone's camera looks at a printed letter.

That picture is the old one from before. The new one failed because the phone was too busy, so I'll look again now that the video is done.

The video is good. The 3D camera scene is too heavy for my windowless test phone to take screenshots of, so I'll just press the shutter once and see what the app receives.

My script's tap missed because the photo picker opened larger than before; the app is fine. I'll tap the photo by its date instead.

The upside-down letter is read correctly and turned the right way up. Only my script was slow, because it can't read the screen while the scan line moves. I'll use plain screenshots for the rest.

The steps work now; reading just takes longer on this slow test phone. I'll give it more time.

The reminder did not come back after the restart. That matters, so I'll find out why: too early, or a real bug.

The setup is right, but Android never woke the app after starting. On this slow test phone the "phone has started" signal may simply come late. Let me look again.

The test phone is still overloaded by its own start-up (load 40), and the start signal is still being handed out app by app. I'll wait and check once more.

The reminder works after a restart, without opening the app. It was only slow because the test phone was still starting up. Everything is tested now, so I'll save the final files.

Four pictures are right, but the reminder picture was taken a moment too late. I'll take the right moment from the recording.

The video shows it well. Saving that picture and finishing the prompt log:

I ran every test I could on a simulated phone, and it found real problems, which I fixed. Real letters on your real phone are still untested. I haven't submitted anything.

## What went wrong, now fixed
| Problem | Now |
|---|---|
| Dark photos: nothing was read | Date and amount are right |
| Bills with a higher price for paying late: the app chose the **late** price | It chooses the normal price |
| Sideways or upside-down photos couldn't be read | The app turns them the right way up |
| The first word of the Hindi bill's name was wrong | It reads "नगर जल विभाग" correctly |

## What works
- **Photos:** the right date and amount were read from all 12 test photos. They include blurry and tilted ones, a credit card bill and a mobile bill. All the letters are made up.
- **Camera:** it opens, and the photo reaches the app. I couldn't point the simulated camera at a letter.
- **Reminder:** it still arrives after a restart, without opening the app.
- **Automatic tests:** all 79 pass.

The app, demo video, pictures and documents are updated. The new app file is `[project folder]\submission\letter-helper.apk`, so use this one, not the earlier one.

## Your phone
I saw your Xiaomi phone connected by USB. I only read its model name and checked whether the app was already installed. If you want me to install the app, keep the phone unlocked, because it will probably ask you to allow it.

**Important on Xiaomi phones:** they often stop apps from starting by themselves. After installing, turn on **Autostart** for Letter Helper in the phone's settings, or you may miss reminders after a restart.

## Your part
Photograph 5–10 real letters with the camera, then tell me which dates or amounts were wrong. Please leave out names, addresses and account numbers, because our prompts become public when you submit.

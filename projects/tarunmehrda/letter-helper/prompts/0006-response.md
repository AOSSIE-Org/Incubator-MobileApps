Starting with the letter and bill helper. First I'll check the Android setup and read AOSSIE's templates and mobile app requirements, so the project is built to their rules from the first file.

My search across the whole disk was a slow way to look for one file, so I'm stopping it. Reading text offline needs a language file inside the app, and I won't download that without your OK.

The app reads letters offline with Tesseract, which needs language files bundled in. Can I download these from GitHub? English: eng.traineddata (4.1 MB) and Hindi: hin.traineddata (1.1 MB), both from tesseract-ocr/tessdata_fast (Apache-2.0 licence). Also aossie-logo.svg (0.2 MB) from AOSSIE's incubator repo, which their rules require on the splash screen.

- **English + Hindi + logo (Recommended)**: 5.4 MB in total. The app can read English and Hindi letters.
- **English + logo only**: 4.3 MB in total. Hindi can be added later.
- **Don't download**: I build everything else, and scanning won't work until you add the files yourself.

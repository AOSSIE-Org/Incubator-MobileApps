import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'data/letter_store.dart';
import 'reminders/reminders.dart';
import 'scan/photo_picker.dart';
import 'scan/scanner.dart';

/// Everything the screens need from the phone. Tests pass in their own.
class Services {
  const Services({
    required this.store,
    required this.reminders,
    required this.scanner,
    required this.photos,
    this.now = DateTime.now,
  });

  final LetterStore store;
  final Reminders reminders;
  final LetterScanner scanner;
  final PhotoPicker photos;
  final DateTime Function() now;

  static Future<Services> open() async {
    final folder = (await getApplicationSupportDirectory()).path;
    final photoFolder = p.join(folder, 'letters');
    return Services(
      store: await LetterStore.open(
        p.join(await getDatabasesPath(), 'letters.db'),
        photoFolder: photoFolder,
      ),
      reminders: await PhoneReminders.open(),
      scanner: TesseractScanner(photoFolder: photoFolder, dataFolder: folder),
      photos: PhonePhotoPicker(),
    );
  }
}

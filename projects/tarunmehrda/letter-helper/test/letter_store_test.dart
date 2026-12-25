import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:letter_helper/data/letter.dart';
import 'package:letter_helper/data/letter_store.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory folder;
  late LetterStore store;

  Future<LetterStore> open() => LetterStore.open(
    p.join(folder.path, 'letters.db'),
    photoFolder: folder.path,
    factory: databaseFactoryFfiNoIsolate,
  );

  setUp(() async {
    sqfliteFfiInit();
    folder = await Directory.systemTemp.createTemp('letters');
    store = await open();
  });

  tearDown(() async {
    await store.close();
    await folder.delete(recursive: true);
  });

  Letter letter(String title, {DateTime? due, bool done = false}) => Letter(
    title: title,
    photoPath: p.join(folder.path, '$title.jpg'),
    due: due,
    done: done,
  );

  test('keeps every detail after the app is closed', () async {
    await store.save(
      Letter(
        title: 'बिजली bill',
        photoPath: p.join(folder.path, 'a.jpg'),
        due: DateTime(2027, 1, 15),
        amountMinor: 125050,
        currency: 'EUR',
        remindDaysBefore: 0,
        done: true,
      ),
    );
    await store.close();
    store = await open();

    final saved = (await store.all()).single;
    expect(saved.id, isNotNull);
    expect(saved.title, 'बिजली bill');
    expect(saved.photoPath, p.join(folder.path, 'a.jpg'));
    expect(saved.due, DateTime(2027, 1, 15));
    expect(saved.amountMinor, 125050);
    expect(saved.currency, 'EUR');
    expect(saved.remindDaysBefore, 0);
    expect(saved.done, isTrue);
  });

  test('keeps empty values empty', () async {
    await store.save(letter('a'));
    final saved = (await store.all()).single;
    expect(saved.due, isNull);
    expect(saved.amountMinor, isNull);
    expect(saved.remindDaysBefore, isNull);
    expect(saved.reminderTime, isNull);
  });

  test('replaces a letter that is saved again', () async {
    final saved = await store.save(letter('a'));
    final again = await store.save(saved.withDone(true));
    expect(again.id, saved.id);
    expect((await store.all()).single.done, isTrue);
  });

  test('lists what is due first, and finished letters last', () async {
    await store.save(letter('no date'));
    await store.save(letter('later', due: DateTime(2027, 2)));
    await store.save(letter('done', due: DateTime(2026), done: true));
    await store.save(letter('sooner', due: DateTime(2027, 1, 9)));
    expect((await store.all()).map((l) => l.title), [
      'sooner',
      'later',
      'no date',
      'done',
    ]);
  });

  test('deletes the photo with the letter', () async {
    final saved = await store.save(letter('a'));
    final other = await store.save(letter('b'));
    await File(saved.photoPath).writeAsString('photo');
    await store.delete(saved);
    expect(File(saved.photoPath).existsSync(), isFalse);
    await store.delete(other); // Its photo was already gone.
    expect(await store.all(), isEmpty);
  });

  test('sets the reminder in the morning, across months', () {
    expect(reminderTimeFor(DateTime(2027, 3, 1), 2), DateTime(2027, 2, 27, 9));
  });
}

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:letter_helper/config.dart';
import 'package:letter_helper/data/letter.dart';
import 'package:letter_helper/data/letter_store.dart';
import 'package:letter_helper/reminders/reminders.dart';
import 'package:letter_helper/scan/page.dart';
import 'package:letter_helper/scan/photo_picker.dart';
import 'package:letter_helper/scan/scanner.dart';
import 'package:letter_helper/services.dart';
import 'package:letter_helper/ui/app.dart';
import 'package:letter_helper/ui/home_header.dart';
import 'package:letter_helper/ui/photo_crop.dart';
import 'package:path/path.dart' as p;

class FakeStore implements LetterStore {
  final letters = <int, Letter>{};
  var fails = false;

  @override
  Future<List<Letter>> all() async => letters.values.toList();

  @override
  Future<Letter> save(Letter letter) async {
    if (fails) throw const FileSystemException('full');
    final saved = letter.withId(letter.id ?? letters.length + 1);
    return letters[saved.id!] = saved;
  }

  @override
  Future<void> delete(Letter letter) async => letters.remove(letter.id);

  @override
  Future<void> close() async {}
}

class FakeReminders implements Reminders {
  final set = <int, DateTime?>{};
  var allowed = true;

  /// Stands for the phone asking about notifications.
  Future<void>? question;

  @override
  Future<bool> update(Letter letter) async {
    await question;
    set[letter.id!] = letter.done ? null : letter.reminderTime;
    return allowed;
  }

  @override
  Future<void> cancel(Letter letter) async => set.remove(letter.id);
}

class FakeScanner implements LetterScanner {
  FakeScanner(this.photoPath);

  final String photoPath;
  List<String>? rows;

  @override
  Future<ScannedPage> scan(String imagePath) async {
    final rows = this.rows;
    if (rows == null) throw const FileSystemException('not a photo');
    return ScannedPage(
      photoPath: photoPath,
      lines: [
        for (final (i, row) in rows.indexed)
          TextLine(row, Rect.fromLTWH(10, 10.0 + 20 * i, 180, 15)),
      ],
    );
  }
}

class FakePhotos implements PhotoPicker {
  String? photo = 'picked.jpg';
  final discarded = <String>[];

  @override
  Future<String?> takePhoto() async => photo;
  @override
  Future<String?> choosePhoto() async => photo;
  @override
  Future<String?> recoverPhoto() async => null;
  @override
  Future<void> discard(String path) async => discarded.add(path);
}

void main() {
  late Directory folder;
  late FakeStore store;
  late FakeReminders reminders;
  late FakeScanner scanner;
  late FakePhotos photos;
  late DateTime now;

  const bill = [
    'City Power Company',
    'Bill date: 01/01/2027  Due date: 15/01/2027',
    'Previous balance Rs. 900.00',
    'Total amount due Rs. 1,250.00',
  ];

  setUp(() {
    folder = Directory.systemTemp.createTempSync('letter');
    store = FakeStore();
    reminders = FakeReminders();
    scanner = FakeScanner(p.join(folder.path, 'letter.png'));
    photos = FakePhotos();
    now = DateTime(2027, 1, 5, 12);
  });

  tearDown(() => folder.deleteSync(recursive: true));

  /// Each step of real file work needs real time, and then a new frame.
  Future<void> finishFileWork(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
  }

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.white, BlendMode.src);
      final image = await recorder.endRecording().toImage(200, 200);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(scanner.photoPath).writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(
      LetterHelperApp(
        openServices: () async => Services(
          store: store,
          reminders: reminders,
          scanner: scanner,
          photos: photos,
          now: () => now,
        ),
      ),
    );
    await tester.pump(splashDuration);
    await tester.pumpAndSettle();
  }

  Future<void> scan(WidgetTester tester, List<String>? rows) async {
    scanner.rows = rows;
    await tester.tap(find.text('Scan a letter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    await finishFileWork(tester);
    await tester.pumpAndSettle();
  }

  bool canSave(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
      .enabled;

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('from photo to reminder', (tester) async {
    await start(tester);
    expect(find.text('Never miss a due date'), findsOneWidget);

    await scan(tester, bill);
    expect(photos.discarded, ['picked.jpg']);
    expect(find.text('City Power Company'), findsOneWidget);
    expect(find.text('15 Jan 2027'), findsOneWidget);
    expect(find.text('₹1,250'), findsOneWidget);
    expect(find.byType(PhotoCrop), findsNWidgets(2));

    // Nothing is saved before both values are checked.
    expect(canSave(tester), isFalse);
    await tap(tester, 'Due date is right');
    expect(canSave(tester), isFalse);
    await tap(tester, 'Amount is right');
    expect(canSave(tester), isTrue);
    await tap(tester, 'Save');

    final saved = store.letters[1]!;
    expect(saved.due, DateTime(2027, 1, 15));
    expect(saved.amountMinor, 125000);
    expect(reminders.set[1], DateTime(2027, 1, 13, 9));
    expect(
      find.text('Saved. You get a reminder on 13 Jan 2027.'),
      findsOneWidget,
    );
    expect(find.text('Due in 10 days'), findsOneWidget);
    expect(File(scanner.photoPath).existsSync(), isTrue);
  });

  testWidgets('another value from the letter must be checked too', (
    tester,
  ) async {
    await start(tester);
    await scan(tester, bill);
    await tap(tester, 'Due date is right');
    await tap(tester, 'Amount is right');
    await tap(tester, '₹900');
    expect(canSave(tester), isFalse);
    await tap(tester, 'Amount is right');
    await tap(tester, 'Save');
    expect(store.letters[1]!.amountMinor, 90000);
  });

  testWidgets('the amount can be corrected by hand', (tester) async {
    await start(tester);
    await scan(tester, const ['Total amount due 21,250.00']);
    expect(find.textContaining('No currency was read'), findsOneWidget);
    await tester.tap(find.text('Change').last);
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'lots');
    await tap(tester, 'OK');
    expect(find.text('Enter an amount, like 1250.00'), findsOneWidget);
    await tester.enterText(field, '1,250.50');
    await tap(tester, 'OK');
    expect(find.text('₹1,250.50'), findsOneWidget);
    await tap(tester, 'Save');
    expect(store.letters[1]!.amountMinor, 125050);
  });

  testWidgets('a letter without values can be saved', (tester) async {
    await start(tester);
    await scan(tester, const []);
    expect(find.textContaining('No due date found'), findsOneWidget);
    expect(find.textContaining('No amount found'), findsOneWidget);
    await tap(tester, 'Save');
    expect(store.letters[1]!.title, 'Letter');
    expect(find.text('No due date'), findsOneWidget);
  });

  testWidgets('warns when day and month could be swapped', (tester) async {
    await start(tester);
    await scan(tester, const ['Pay by 03/04/2027']);
    expect(find.textContaining('other way round'), findsOneWidget);
  });

  testWidgets('offers no reminder in the past', (tester) async {
    await start(tester);
    await scan(tester, const ['Pay by 06/01/2027']);
    expect(find.text('On the day'), findsOneWidget);
    expect(find.text('1 day before'), findsNothing);
    await tap(tester, 'Due date is right');
    await tap(tester, 'Save');
    expect(reminders.set[1], DateTime(2027, 1, 6, 9));
  });

  testWidgets('says so when notifications are not allowed', (tester) async {
    reminders.allowed = false;
    await start(tester);
    await scan(tester, const ['Pay by 15/01/2027']);
    await tap(tester, 'Due date is right');
    await tap(tester, 'Save');
    expect(store.letters, hasLength(1));
    expect(find.textContaining('without a reminder'), findsOneWidget);
  });

  testWidgets('leaving without saving deletes the photo', (tester) async {
    await start(tester);
    await scan(tester, bill);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await finishFileWork(tester);
    expect(store.letters, isEmpty);
    expect(File(scanner.photoPath).existsSync(), isFalse);
  });

  testWidgets('explains when a photo cannot be read', (tester) async {
    await start(tester);
    await scan(tester, null);
    expect(find.textContaining('could not be read'), findsOneWidget);
    expect(find.text('Scan a letter'), findsOneWidget);
  });

  testWidgets('nothing happens when no photo is taken', (tester) async {
    photos.photo = null;
    await start(tester);
    await scan(tester, bill);
    expect(find.text('Never miss a due date'), findsOneWidget);
  });

  testWidgets('keeps the values on screen when saving fails', (tester) async {
    store.fails = true;
    await start(tester);
    await scan(tester, const ['Pay by 15/01/2027']);
    await tap(tester, 'Due date is right');
    await tap(tester, 'Save');
    expect(find.text('Not saved. Please try again.'), findsOneWidget);
    expect(canSave(tester), isTrue);
  });

  group('a saved letter', () {
    setUp(() {
      store.letters[1] = Letter(
        id: 1,
        title: 'Water bill',
        photoPath: scanner.photoPath,
        due: DateTime(2027, 1, 3),
        amountMinor: 50000,
      );
    });

    testWidgets('shows when it is late, until it is done', (tester) async {
      await start(tester);
      expect(find.text('Overdue by 2 days'), findsOneWidget);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      expect(store.letters[1]!.done, isTrue);
      expect(reminders.set, {1: null});
    });

    testWidgets('can be changed', (tester) async {
      await start(tester);
      await tap(tester, 'Water bill');
      await finishFileWork(tester);
      await tester.enterText(find.byType(TextField), 'Gas bill');
      await tester.tap(find.text('Remove').first);
      await tester.pumpAndSettle();
      expect(find.text('Add a due date to get a reminder.'), findsOneWidget);
      await tap(tester, 'Save');
      expect(store.letters, hasLength(1));
      expect(store.letters[1]!.title, 'Gas bill');
      expect(store.letters[1]!.due, isNull);
    });

    testWidgets('gets a new date from the calendar', (tester) async {
      await start(tester);
      await tap(tester, 'Water bill');
      await finishFileWork(tester);
      await tester.tap(find.text('Change').first);
      await tester.pumpAndSettle();
      await tap(tester, '20');
      await tap(tester, 'OK');
      await tap(tester, 'Save');
      expect(store.letters[1]!.due, DateTime(2027, 1, 20));
      expect(reminders.set[1], DateTime(2027, 1, 18, 9));
    });

    testWidgets('is deleted only after asking', (tester) async {
      reminders.set[1] = null;
      await start(tester);
      await tap(tester, 'Water bill');
      await finishFileWork(tester);
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tap(tester, 'Keep');
      expect(store.letters, hasLength(1));
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tap(tester, 'Delete');
      expect(store.letters, isEmpty);
      expect(reminders.set, isEmpty);
      expect(find.text('Deleted.'), findsOneWidget);
    });
  });

  testWidgets('counts the days again when the app is reopened', (tester) async {
    store.letters[1] = Letter(
      id: 1,
      title: 'City Power Company',
      photoPath: scanner.photoPath,
      due: DateTime(2027, 1, 15),
    );
    await start(tester);
    expect(find.textContaining('Due in 10 days'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = DateTime(2027, 1, 13, 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.textContaining('Due in 2 days'), findsOneWidget);
  });

  testWidgets('nothing can be changed while saving', (tester) async {
    await start(tester);
    await scan(tester, bill);
    await tap(tester, 'Due date is right');
    await tap(tester, 'Amount is right');

    final answer = Completer<void>();
    reminders.question = answer.future;
    await tap(tester, 'Save');
    await tester.tap(find.text('₹900'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Please check'), findsNothing);

    answer.complete();
    await tester.pumpAndSettle();
    expect(store.letters.values.single.amountMinor, 125000);
    expect(find.text('Your letters'), findsOneWidget);
  });

  testWidgets('shows what is open, the most urgent first', (tester) async {
    Letter letter(int id, String title, int? day, int? amount, String money) =>
        Letter(
          id: id,
          title: title,
          photoPath: scanner.photoPath,
          due: day == null ? null : DateTime(2027, 1, day),
          amountMinor: amount,
          currency: money,
          done: title == 'Paid bill',
        );
    store.letters.addAll({
      1: letter(1, 'Later bill', 20, 10000, 'INR'),
      2: letter(2, 'Sooner bill', 7, 25050, 'INR'),
      3: letter(3, 'Late bill', 2, 500, 'USD'),
      4: letter(4, 'Paid bill', 9, 99900, 'INR'),
      5: letter(5, 'Note', null, null, 'INR'),
    });
    await start(tester);

    // The paid bill does not count.
    final header = find.byType(HomeHeader);
    Finder inHeader(String text) =>
        find.descendant(of: header, matching: find.textContaining(text));
    final total = tester.widget<Text>(inHeader('₹350.50'));
    expect(total.data!.split(' + ').toSet(), {'₹350.50', r'$5'});
    expect(inHeader('1 is late'), findsOneWidget);
    expect(inHeader('Next: 7 Jan 2027'), findsOneWidget);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    final order = [
      'Late bill',
      'Sooner bill',
      'Later bill',
      'Note',
      'Paid bill',
    ];
    final tops = order.map(top).toList();
    expect(tops, [...tops]..sort());
  });

  testWidgets('fits large text on a small phone', (tester) async {
    store.letters[1] = Letter(
      id: 1,
      title: 'A company with quite a long name in the city of Example',
      photoPath: scanner.photoPath,
      due: DateTime(2027, 1, 15),
      amountMinor: 123456789,
    );
    await start(tester);
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tap(tester, 'Scan a letter');
    expect(tester.takeException(), isNull);
  });

  testWidgets('about page shows AOSSIE and the privacy promise', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byTooltip('About'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('AOSSIE'), findsOneWidget);
    expect(
      find.textContaining('no permission to use the internet'),
      findsOneWidget,
    );
  });

  testWidgets('says so when the letters cannot be opened', (tester) async {
    await tester.pumpWidget(
      LetterHelperApp(openServices: () async => throw StateError('broken')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be opened'), findsOneWidget);
  });
}

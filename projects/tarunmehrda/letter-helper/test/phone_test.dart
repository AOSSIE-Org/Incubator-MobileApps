// The parts that talk to Android, with the Android side replaced.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:letter_helper/config.dart';
import 'package:letter_helper/data/letter.dart';
import 'package:letter_helper/reminders/reminders.dart';
import 'package:letter_helper/scan/photo_picker.dart';
import 'package:letter_helper/scan/scanner.dart';
import 'package:path/path.dart' as p;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void answer(MethodChannel channel, Object? Function(MethodCall) reply) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return reply(call);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  setUp(calls.clear);

  group('scanner', () {
    const channel = MethodChannel('org.aossie.letter_helper/scanner');
    late Directory folder;
    late TesseractScanner scanner;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('scanner_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      scanner = TesseractScanner(
        photoFolder: p.join(folder.path, 'letters'),
        dataFolder: folder.path,
      );
    });

    test('installs the languages and joins the columns of a row', () async {
      Map<String, Object> line(String text, int left) => {
        'text': text,
        'left': left,
        'top': 10,
        'right': left + 50,
        'bottom': 30,
      };
      answer(
        channel,
        (_) => {
          'width': 300,
          'height': 400,
          'lines': [line('Due date', 0), line('08/01/2027', 200)],
        },
      );

      final page = await scanner.scan('photo.jpg');

      expect(page.lines.single.text, 'Due date  08/01/2027');
      expect(page.lines.single.box, const Rect.fromLTRB(0, 10, 250, 30));
      expect(p.dirname(page.photoPath), p.join(folder.path, 'letters'));
      final request = calls.single.arguments as Map;
      expect(request['imagePath'], 'photo.jpg');
      expect(request['outputPath'], page.photoPath);
      for (final language in ocrLanguages) {
        final file = File(
          p.join(folder.path, 'tessdata', '$language.traineddata'),
        );
        expect(file.lengthSync(), greaterThan(1000000));
      }
    });

    test('repairs a language file that was only half written', () async {
      answer(channel, (_) => {'width': 1, 'height': 1, 'lines': <Object>[]});
      final file = File(p.join(folder.path, 'tessdata', 'eng.traineddata'))
        ..createSync(recursive: true)
        ..writeAsStringSync('half');
      await scanner.scan('photo.jpg');
      expect(file.lengthSync(), greaterThan(1000000));
    });

    test('reports a photo that cannot be read', () {
      answer(channel, (_) => throw PlatformException(code: 'scan_failed'));
      expect(scanner.scan('photo.jpg'), throwsA(isA<PlatformException>()));
    });
  });

  group('reminders', () {
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final day = DateTime.now().add(const Duration(days: 30));
    final due = DateTime(day.year, day.month, day.day);

    Letter letter({bool done = false, DateTime? on}) => Letter(
      id: 7,
      title: 'Power company',
      due: on ?? due,
      remindDaysBefore: 2,
      photoPath: 'photo.jpg',
      done: done,
    );

    Future<PhoneReminders> open({bool allowed = true}) {
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      answer(
        channel,
        (call) => switch (call.method) {
          'initialize' => true,
          'requestNotificationsPermission' => allowed,
          _ => null,
        },
      );
      return PhoneReminders.open();
    }

    List<String> methods() => [for (final call in calls) call.method];

    test('is set for nine in the morning, two days before', () async {
      final reminders = await open();
      expect(await reminders.update(letter()), isTrue);
      final set = calls.singleWhere((c) => c.method == 'zonedSchedule');
      final arguments = set.arguments as Map;
      expect(arguments['id'], 7);
      final time = DateTime.parse('${arguments['scheduledDateTime']}Z');
      expect(time.toLocal(), DateTime(due.year, due.month, due.day - 2, 9));
      expect(arguments['timeZoneName'], 'Etc/UTC');
    });

    test('is not set when notifications are refused', () async {
      final reminders = await open(allowed: false);
      expect(await reminders.update(letter()), isFalse);
      expect(methods(), isNot(contains('zonedSchedule')));
    });

    test('is removed when the letter is done or the time is past', () async {
      final reminders = await open();
      expect(await reminders.update(letter(done: true)), isTrue);
      expect(await reminders.update(letter(on: DateTime(2020))), isTrue);
      expect(methods().where((m) => m == 'cancel'), hasLength(2));
      expect(methods(), isNot(contains('zonedSchedule')));
    });
  });

  test('the temporary copy of a photo is removed', () async {
    final folder = Directory.systemTemp.createTempSync('picker_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File(p.join(folder.path, 'photo.jpg'))..createSync();
    final picker = PhonePhotoPicker();
    await picker.discard(file.path);
    expect(file.existsSync(), isFalse);
    await picker.discard(file.path); // Already gone: no error.
  });
}

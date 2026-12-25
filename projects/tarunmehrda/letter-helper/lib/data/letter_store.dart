import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'letter.dart';

/// Keeps the letters on this phone.
class LetterStore {
  LetterStore._(this._db, this._photoFolder);

  final Database _db;
  final String _photoFolder;

  static Future<LetterStore> open(
    String path, {
    required String photoFolder,
    DatabaseFactory? factory,
  }) async {
    final db = await (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE letters (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            photo TEXT NOT NULL,
            due TEXT,
            amount_minor INTEGER,
            currency TEXT NOT NULL,
            remind_days_before INTEGER,
            done INTEGER NOT NULL
          )'''),
      ),
    );
    return LetterStore._(db, photoFolder);
  }

  /// Open letters first, then by due date. Letters without one come last.
  Future<List<Letter>> all() async {
    final rows = await _db.query(
      'letters',
      orderBy: 'done, due IS NULL, due, id DESC',
    );
    return [for (final row in rows) _fromRow(row)];
  }

  /// Adds the letter, or replaces the saved one with the same id.
  Future<Letter> save(Letter letter) async {
    final id = await _db.insert(
      'letters',
      _toRow(letter),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return letter.withId(id);
  }

  /// Deletes the letter and its photo.
  Future<void> delete(Letter letter) async {
    await _db.delete('letters', where: 'id = ?', whereArgs: [letter.id]);
    final photo = File(letter.photoPath);
    if (await photo.exists()) await photo.delete();
  }

  Future<void> close() => _db.close();

  Map<String, Object?> _toRow(Letter letter) => {
    'id': letter.id,
    'title': letter.title,
    'photo': p.basename(letter.photoPath),
    'due': letter.due?.toIso8601String().substring(0, 10),
    'amount_minor': letter.amountMinor,
    'currency': letter.currency,
    'remind_days_before': letter.remindDaysBefore,
    'done': letter.done ? 1 : 0,
  };

  Letter _fromRow(Map<String, Object?> row) => Letter(
    id: row['id'] as int,
    title: row['title'] as String,
    photoPath: p.join(_photoFolder, row['photo'] as String),
    due: switch (row['due']) {
      final String due => DateTime.parse(due),
      _ => null,
    },
    amountMinor: row['amount_minor'] as int?,
    currency: row['currency'] as String,
    remindDaysBefore: row['remind_days_before'] as int?,
    done: row['done'] == 1,
  );
}

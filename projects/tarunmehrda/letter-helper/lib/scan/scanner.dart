import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../config.dart';
import 'page.dart';

abstract interface class LetterScanner {
  /// Reads the photo and stores an upright copy of it for the app.
  Future<ScannedPage> scan(String imagePath);
}

/// Reads letters on the phone itself, with Tesseract.
class TesseractScanner implements LetterScanner {
  TesseractScanner({required this.photoFolder, required this.dataFolder});

  static const _channel = MethodChannel('org.aossie.letter_helper/scanner');

  final String photoFolder;

  /// Tesseract looks for its language files in `tessdata` in this folder.
  final String dataFolder;

  @override
  Future<ScannedPage> scan(String imagePath) async {
    await _installLanguages();
    await Directory(photoFolder).create(recursive: true);
    final name = '${DateTime.now().microsecondsSinceEpoch}.jpg';
    final photoPath = p.join(photoFolder, name);
    final page = await _channel.invokeMapMethod<String, Object?>('scan', {
      'imagePath': imagePath,
      'outputPath': photoPath,
      'dataPath': dataFolder,
      'attempts': ocrAttempts,
      'goodConfidence': ocrGoodConfidence,
      'maxSide': maxPhotoSide,
      'jpegQuality': photoJpegQuality,
    });
    return ScannedPage(
      photoPath: photoPath,
      lines: joinRows([
        for (final line in (page!['lines']! as List).cast<Map>())
          TextLine(
            line['text'] as String,
            Rect.fromLTRB(
              (line['left'] as int).toDouble(),
              (line['top'] as int).toDouble(),
              (line['right'] as int).toDouble(),
              (line['bottom'] as int).toDouble(),
            ),
          ),
      ]),
    );
  }

  /// Tesseract cannot read files inside the app package, so they are copied.
  Future<void> _installLanguages() async {
    final folder = Directory(p.join(dataFolder, 'tessdata'));
    await folder.create(recursive: true);
    for (final language in ocrLanguages) {
      final name = '$language.traineddata';
      final data = await rootBundle.load('assets/tessdata/$name');
      final file = File(p.join(folder.path, name));
      if (await file.exists() && await file.length() == data.lengthInBytes) {
        continue;
      }
      await file.writeAsBytes(Uint8List.sublistView(data), flush: true);
    }
  }
}

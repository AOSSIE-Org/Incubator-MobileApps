import 'dart:io';

import 'package:image_picker/image_picker.dart';

abstract interface class PhotoPicker {
  /// Path of the photo, or null when the user changed their mind.
  Future<String?> takePhoto();
  Future<String?> choosePhoto();

  /// Android may close the app while the camera is open. This returns the
  /// photo that was taken in that case.
  Future<String?> recoverPhoto();

  /// Removes the picker's temporary copy.
  Future<void> discard(String path);
}

class PhonePhotoPicker implements PhotoPicker {
  final _picker = ImagePicker();

  @override
  Future<String?> takePhoto() => _pick(ImageSource.camera);

  @override
  Future<String?> choosePhoto() => _pick(ImageSource.gallery);

  Future<String?> _pick(ImageSource source) async =>
      (await _picker.pickImage(source: source))?.path;

  @override
  Future<String?> recoverPhoto() async =>
      (await _picker.retrieveLostData()).file?.path;

  @override
  Future<void> discard(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}

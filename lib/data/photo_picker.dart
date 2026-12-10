import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Takes or chooses a photo and returns a small JPEG, about 640 px wide.
typedef PhotoPicker = Future<Uint8List?> Function(ImageSource source);

final photoPickerProvider = Provider<PhotoPicker>((_) => _pickPhoto);

Future<Uint8List?> _pickPhoto(ImageSource source) async {
  if (kIsWeb) {
    final photo = await ImagePicker().pickImage(
      source: source,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 72,
    );
    return photo?.readAsBytes();
  }
  final photo = await ImagePicker().pickImage(source: source);
  if (photo == null) return null;
  try {
    // Re-encoding also drops EXIF data such as the GPS position.
    final jpeg = await FlutterImageCompress.compressWithFile(
      photo.path,
      minWidth: 480,
      minHeight: 480,
      quality: 72,
    );
    return jpeg ?? (throw const FormatException('unreadable photo'));
  } finally {
    // The picker leaves a full-size copy in the cache.
    try {
      final temp = File(photo.path);
      if (await temp.exists()) await temp.delete();
    } catch (_) {}
  }
}

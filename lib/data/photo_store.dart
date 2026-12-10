import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Keeps photos out of the database file so that deleting one really removes
/// it. What [save] returns goes into `photoPath`.
abstract interface class PhotoStore {
  Future<String> save(Uint8List jpeg);
  Future<void> delete(String path);
  Future<void> deleteAll();
  ImageProvider image(String path);
}

class FilePhotoStore implements PhotoStore {
  FilePhotoStore(this._dir);

  static Future<FilePhotoStore> open() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'photos'));
    await dir.create(recursive: true);
    return FilePhotoStore(dir);
  }

  final Directory _dir;

  File _file(String name) => File(p.join(_dir.path, p.basename(name)));

  @override
  Future<String> save(Uint8List jpeg) async {
    final name = '${const Uuid().v4()}.jpg';
    await _file(name).writeAsBytes(jpeg, flush: true);
    return name;
  }

  @override
  Future<void> delete(String path) async {
    await image(path).evict();
    final f = _file(path);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<void> deleteAll() async {
    await for (final f in _dir.list()) {
      if (f is File) await delete(f.path);
    }
  }

  @override
  ImageProvider image(String path) => FileImage(_file(path));
}

/// For the browser build and tests, where there is no file system: the photo
/// travels inside the path as a data URI and goes away with the record.
class InlinePhotoStore implements PhotoStore {
  @override
  Future<String> save(Uint8List jpeg) async =>
      'data:image/jpeg;base64,${base64Encode(jpeg)}';

  @override
  Future<void> delete(String path) async {}

  @override
  Future<void> deleteAll() async {}

  @override
  ImageProvider image(String path) =>
      MemoryImage(UriData.parse(path).contentAsBytes());
}

Future<PhotoStore> openPhotoStore() async =>
    kIsWeb ? InlinePhotoStore() : await FilePhotoStore.open();

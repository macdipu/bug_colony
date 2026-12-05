import 'dart:io';

import 'package:bug_colony/features/progress/data/blob_store.dart';

/// Stores each blob as `<dir>/<key>.json`. Writes go to a temp file that
/// is flushed and then renamed over the old one; rename is atomic on the
/// same file system, so an app kill never leaves a broken save.
class FileBlobStore implements BlobStore {
  FileBlobStore(this.directory);

  final Directory directory;

  File _file(String key) => File('${directory.path}/$key.json');

  @override
  Future<String?> read(String key) async {
    final file = _file(key);
    return file.existsSync() ? await file.readAsString() : null;
  }

  @override
  Future<void> write(String key, String value) async {
    await directory.create(recursive: true);
    final tmp = File('${directory.path}/$key.json.tmp');
    await tmp.writeAsString(value, flush: true);
    await tmp.rename(_file(key).path);
  }
}

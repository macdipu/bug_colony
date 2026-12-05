/// Named text blobs on the device. Behind an interface so tests and
/// future cloud sync swap the backend (CLAUDE.md §3).
abstract class BlobStore {
  /// The blob's text, or null when it was never written.
  Future<String?> read(String key);

  /// Replaces the blob. Must be all-or-nothing: a crash mid-write leaves
  /// the old text, never a half-written one.
  Future<void> write(String key, String value);
}

/// In-memory store for tests.
class MemoryBlobStore implements BlobStore {
  final Map<String, String> blobs = {};
  int writes = 0;

  @override
  Future<String?> read(String key) async => blobs[key];

  @override
  Future<void> write(String key, String value) async {
    writes++;
    blobs[key] = value;
  }
}

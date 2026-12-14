import '../catalog/catalog.dart';

/// Reads and records recently played audio independently of discovery and saved items.
abstract interface class ListeningHistoryRepository {
  Future<List<MediaItem>> read();
  Future<void> record(MediaItem item);
}

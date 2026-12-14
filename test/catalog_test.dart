import 'package:flutter_test/flutter_test.dart';

import 'support/demo_catalog.dart';

import 'package:podcast_ai/domain/catalog/catalog.dart';

/// Checks catalog IDs, media lookup and query matching.
void main() {
  final catalog = createDemoCatalog();

  test('lookup and search distinguish items sharing a title', () {
    expect(catalog.find('starboy')?.kind, MediaKind.song);
    expect(catalog.find('starboy-album')?.kind, MediaKind.album);
    expect(catalog.find('missing'), isNull);
    expect(catalog.search('starboy').map((item) => item.id), [
      'starboy',
      'starboy-album',
    ]);
  });

  test('search supports multiple words, case and optional media kind', () {
    final results = catalog.search('  dAfT    Weeknd ', kind: MediaKind.song);
    expect(results.single.id, 'starboy');
    expect(catalog.search('jordan', kind: MediaKind.artist), isEmpty);
    expect(catalog.search(' ', kind: MediaKind.podcast), hasLength(2));
    expect(catalog.search(' '), catalog.items);
  });

  test('the sample catalog has unique ids and valid related items', () {
    expect(
      catalog.items.map((item) => item.id).toSet(),
      hasLength(catalog.items.length),
    );
    for (final item in catalog.items) {
      for (final id in item.relatedIds) {
        expect(catalog.find(id), isNotNull, reason: '${item.id} links to $id');
      }
    }
  });
}

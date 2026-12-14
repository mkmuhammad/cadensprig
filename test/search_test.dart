import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_catalog.dart';
import 'support/demo_app.dart';

import 'package:podcast_ai/presentation/search/search_model.dart';

/// Checks query state, category filters and the search-to-detail route.
void main() {
  test('recent searches are trimmed, deduplicated and bounded', () {
    final model = SearchModel(createDemoCatalog());
    addTearDown(model.dispose);
    for (final query in ['a', 'b', 'c', 'd', 'e', 'f', '  D  ']) {
      model.setQuery(query);
      model.rememberQuery();
    }
    expect(model.recent, ['D', 'f', 'e', 'c', 'b']);
    model.clearRecent();
    expect(model.recent, isEmpty);
  });

  test('the Podcasts filter includes shows and episodes', () {
    final model = SearchModel(createDemoCatalog())
      ..select(SearchFilter.podcasts);
    addTearDown(model.dispose);
    model.setQuery('open air');
    expect(model.results.map((item) => item.id), [
      'finding-perspective',
      'open-air',
    ]);
  });

  testWidgets('browse, search, filter and return to the same results', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(demoApp());
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Browse'), findsOneWidget);

    await tester.tap(find.text('Podcasts'));
    await tester.pumpAndSettle();
    expect(find.text('4 results'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.enterText(find.byType(TextField), 'starboy');
    await tester.pumpAndSettle();
    expect(find.text('2 results'), findsOneWidget);

    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();
    expect(find.text('1 result'), findsOneWidget);
    await tester.tap(find.text('Starboy'));
    await tester.pumpAndSettle();
    expect(find.text('The Weeknd’s 2016 studio album.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('starboy'), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

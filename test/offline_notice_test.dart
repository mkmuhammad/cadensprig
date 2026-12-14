import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/presentation/listening/offline_notice.dart';

/// Checks offline status changes preserve the current route state.
void main() {
  testWidgets(
    'the offline notice appears and clears without replacing the page',
    (tester) async {
      final online = StreamController<bool>();
      addTearDown(online.close);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              OfflineNotice(online: online.stream, child: child!),
          home: const Scaffold(body: TextField()),
        ),
      );
      await tester.enterText(find.byType(TextField), 'jazz');
      online.add(false);
      await tester.pump();
      expect(find.textContaining('You’re offline'), findsOneWidget);
      expect(find.text('jazz'), findsOneWidget);
      online.add(true);
      await tester.pump();
      expect(find.textContaining('You’re offline'), findsNothing);
      expect(find.text('jazz'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}

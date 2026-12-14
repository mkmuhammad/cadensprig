import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/presentation/listening/listening_theme.dart';
import 'package:podcast_ai/widgets/app_loading.dart';

/// Checks themed, localized loading and reduced-motion behavior.
void main() {
  testWidgets('loading uses the active theme and a localized live region', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final theme = listeningTheme(brightness: Brightness.dark);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        locale: const Locale('de'),
        supportedLocales: const [Locale('de')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const Scaffold(body: AppLoading(label: 'Searching music')),
      ),
    );
    expect(find.text('Musik wird gesucht'), findsOneWidget);
    expect(find.bySemanticsLabel('Musik wird gesucht'), findsOneWidget);
    final progress = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(progress.color, theme.colorScheme.primary);
    semantics.dispose();
  });

  testWidgets(
    'the compact loader respects reduced motion and retains its label',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Center(
              child: AppLoading(label: 'Loading track', compact: true),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.bySemanticsLabel('Loading track'), findsOneWidget);
      semantics.dispose();
    },
  );
}

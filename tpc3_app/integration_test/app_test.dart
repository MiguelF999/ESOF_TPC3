import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:tpc3_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Counter acceptance tests', () {
    testWidgets('AC-1: Counter starts at 0 and increments to 1',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(find.text('1'), findsNothing);

      await tester.tap(find.byKey(const Key('incrementBtn')));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsNothing);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('AC-2: Counter decrements from 1 back to 0',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('incrementBtn')));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.byKey(const Key('decrementBtn')));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(find.text('1'), findsNothing);
    });

    testWidgets('AC-3: Counter does not go below 0',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('decrementBtn')));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
      expect(find.text('-1'), findsNothing);
    });
  });

  group('Greeting widget acceptance tests', () {
    testWidgets('AC-4: Typing a name shows "Hello <name>"',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      expect(find.text('Hello Alice'), findsNothing);

      await tester.tap(find.byKey(const Key('nameField')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('nameField')), 'Alice');
      await tester.pumpAndSettle();

      expect(find.text('Hello Alice'), findsOneWidget);
    });

    testWidgets('AC-5: Clearing the name field hides the greeting',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('nameField')), 'Bob');
      await tester.pumpAndSettle();
      expect(find.text('Hello Bob'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('nameField')), '');
      await tester.pumpAndSettle();

      expect(find.text('Hello Bob'), findsNothing);
      expect(find.textContaining('Hello'), findsNothing);
    });
  });

  group('Background colour acceptance tests', () {
    testWidgets('AC-6: Background colour changes on each button press',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      Color getScaffoldBgColor() {
        final scaffold =
            tester.widget<Scaffold>(find.byType(Scaffold).first);
        return scaffold.backgroundColor!;
      }

      expect(getScaffoldBgColor(), equals(Colors.white));

      final List<Color> expectedCycle = [
        const Color(0xFFB3E5FC),
        const Color(0xFFC8E6C9),
        const Color(0xFFFFF9C4),
        const Color(0xFFF8BBD0),
        Colors.white,
      ];

      for (final expected in expectedCycle) {
        await tester.tap(find.byKey(const Key('changeBgBtn')));
        await tester.pumpAndSettle();
        expect(getScaffoldBgColor(), equals(expected),
            reason: 'Expected colour $expected after button press');
      }
    });

    testWidgets('AC-7: Background colour cycles through all 5 distinct colours',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final Set<Color> seenColors = {};

      Color getScaffoldBgColor() {
        final scaffold =
            tester.widget<Scaffold>(find.byType(Scaffold).first);
        return scaffold.backgroundColor!;
      }

      seenColors.add(getScaffoldBgColor());

      for (int i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const Key('changeBgBtn')));
        await tester.pumpAndSettle();
        seenColors.add(getScaffoldBgColor());
      }

      expect(seenColors.length, equals(5));
    });
  });
}

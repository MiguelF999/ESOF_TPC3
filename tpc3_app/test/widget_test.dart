import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tpc3_app/main.dart';

void main() {
  // ─── Counter tests ────────────────────────────────────────────────────────

  testWidgets('AC-1: Counter starts at 0 and increments to 1',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byKey(const Key('incrementBtn')));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('AC-2: Counter decrements from 1 back to 0',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Increment to 1 first
    await tester.tap(find.byKey(const Key('incrementBtn')));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    // Then decrement back to 0
    await tester.tap(find.byKey(const Key('decrementBtn')));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('AC-3: Counter does not go below 0',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Counter starts at 0, tap decrement — must stay at 0
    await tester.tap(find.byKey(const Key('decrementBtn')));
    await tester.pump();

    expect(find.text('0'), findsOneWidget);
    expect(find.text('-1'), findsNothing);
  });

  // ─── Greeting widget tests ────────────────────────────────────────────────

  testWidgets('AC-4: Greeting shows "Hello <name>" after typing a name',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Initially no greeting shown
    expect(find.text('Hello Alice'), findsNothing);

    // Type a name into the text field
    await tester.enterText(find.byKey(const Key('nameField')), 'Alice');
    await tester.pump();

    expect(find.text('Hello Alice'), findsOneWidget);
  });

  testWidgets('AC-5: Greeting is empty when name field is cleared',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(const Key('nameField')), 'Bob');
    await tester.pump();
    expect(find.text('Hello Bob'), findsOneWidget);

    // Clear the name
    await tester.enterText(find.byKey(const Key('nameField')), '');
    await tester.pump();
    expect(find.text('Hello Bob'), findsNothing);
    // The greeting Text widget renders empty string — just confirm 'Hello' is gone
    expect(find.textContaining('Hello'), findsNothing);
  });

  // ─── Background colour tests ──────────────────────────────────────────────

  testWidgets('AC-6: Background colour changes on each button press',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    Color getScaffoldBgColor() {
      final scaffold =
          tester.widget<Scaffold>(find.byType(Scaffold).first);
      return scaffold.backgroundColor!;
    }

    // Initial colour is white
    expect(getScaffoldBgColor(), equals(Colors.white));

    // Each press should change to a different colour from the palette
    final List<Color> expectedCycle = [
      const Color(0xFFB3E5FC), // light blue
      const Color(0xFFC8E6C9), // light green
      const Color(0xFFFFF9C4), // light yellow
      const Color(0xFFF8BBD0), // light pink
      Colors.white,             // wraps back to white
    ];

    for (final expected in expectedCycle) {
      await tester.tap(find.byKey(const Key('changeBgBtn')));
      await tester.pump();
      expect(getScaffoldBgColor(), equals(expected),
          reason: 'Expected $expected after button press');
    }
  });

  testWidgets('AC-7: Background colour cycles through all 5 colours',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final Set<Color> seenColors = {};

    Color getScaffoldBgColor() {
      final scaffold =
          tester.widget<Scaffold>(find.byType(Scaffold).first);
      return scaffold.backgroundColor!;
    }

    seenColors.add(getScaffoldBgColor()); // initial white

    for (int i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const Key('changeBgBtn')));
      await tester.pump();
      seenColors.add(getScaffoldBgColor());
    }

    // 5 taps starting from white visits all 5 colours + wraps back to white
    // so we should have seen exactly 5 distinct colours
    expect(seenColors.length, equals(5));
  });
}

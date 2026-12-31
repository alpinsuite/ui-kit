import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

import 'slate_test_harness.dart';

void main() {
  late num size;
  late List<num> asked;
  late FocusNode document;

  setUp(() {
    size = 12;
    asked = <num>[];
    document = FocusNode();
  });
  tearDown(() => document.dispose());

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, set) => Column(
            children: <Widget>[
              SlateCombo<num>(
                value: size,
                values: const <num>[8, 12, 24],
                labelOf: (v) => '$v',
                parse: num.tryParse,
                onChanged: (v) => set(() {
                  asked.add(v);
                  size = v;
                }),
              ),
              Focus(
                focusNode: document,
                autofocus: true,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String shown(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  testWidgets('takes what is typed on Enter, once, and gives the focus back', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '1');
    await tester.enterText(find.byType(EditableText), '10.5');
    expect(asked, isEmpty);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(asked, <num>[10.5]);
    expect(shown(tester), '10.5');
    expect(document.hasFocus, isTrue);
  });

  testWidgets('takes it on being left, too', (tester) async {
    await show(tester);
    await tester.tap(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), '13');
    document.requestFocus();
    await tester.pumpAndSettle();
    expect(asked, <num>[13]);
  });

  testWidgets('puts the value back for Escape and for nonsense', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), '99');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(shown(tester), '12');
    await tester.tap(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'big');
    document.requestFocus();
    await tester.pumpAndSettle();
    expect(shown(tester), '12');
    expect(asked, isEmpty);
  });

  testWidgets('has a list, from the chevron and from the down arrow', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byType(SlateIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24').last);
    await tester.pumpAndSettle();
    expect(asked, <num>[24]);
    expect(shown(tester), '24');

    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(asked, <num>[24, 12]);
    expect(document.hasFocus, isTrue);
  });

  testWidgets('follows its owner while nobody is typing in it', (tester) async {
    await show(tester);
    size = 8;
    (tester.element(find.byType(StatefulBuilder)) as StatefulElement)
        .markNeedsBuild();
    await tester.pumpAndSettle();
    expect(shown(tester), '8');
  });

  testWidgets('writes the rest of a name that is begun', (tester) async {
    String? got;
    await tester.pumpWidget(
      wrap(
        SlateCombo<String>(
          value: 'Arial',
          values: const <String>['Arial', 'Garamond', 'Georgia', 'Georgia Pro'],
          labelOf: (v) => v,
          parse: (text) => text,
          completes: true,
          width: 120,
          onChanged: (v) => got = v,
        ),
      ),
    );
    final field = find.byType(EditableText);
    TextEditingController text() =>
        tester.widget<EditableText>(field).controller;
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'g');
    expect(text().text, 'Garamond');
    expect(text().selection.textInside(text().text), 'aramond');
    await tester.enterText(field, 'ge');
    expect(text().text, 'Georgia');
    // Taken away again, it stays away.
    await tester.enterText(field, 'ge');
    expect(text().text, 'ge');
    await tester.enterText(field, 'geo');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(got, 'Georgia');
  });

  testWidgets('a pointer at rest under the list chooses nothing', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    // Where the last row is going to be.
    await mouse.addPointer(
      location:
          tester.getBottomLeft(find.byType(SlateCombo<num>)) +
          const Offset(20, 70),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(
      tester
          .getRect(find.text('24'))
          .inflate(20)
          .contains(
            tester.getBottomLeft(find.byType(SlateCombo<num>)) +
                const Offset(20, 70),
          ),
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    // From 12, which it is, to the one above.
    expect(shown(tester), '8');
  });
}

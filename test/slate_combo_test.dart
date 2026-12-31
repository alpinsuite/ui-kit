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
}

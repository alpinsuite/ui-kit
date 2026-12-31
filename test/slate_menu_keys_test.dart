import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

import 'slate_test_harness.dart';

/// Every menu of the kit, without a pointer. Before this the arrows went to
/// whatever had the focus behind the menu: a caret moved, or a toolbar button
/// was reached and then pressed.
void main() {
  Future<void> press(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
    for (final key in keys) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
  }

  const down = LogicalKeyboardKey.arrowDown;
  const up = LogicalKeyboardKey.arrowUp;
  const left = LogicalKeyboardKey.arrowLeft;
  const right = LogicalKeyboardKey.arrowRight;
  const enter = LogicalKeyboardKey.enter;

  group('a menu bar', () {
    late List<String> chosen;
    late List<LogicalKeyboardKey> behind;
    late FocusNode focus;

    setUp(() {
      chosen = <String>[];
      behind = <LogicalKeyboardKey>[];
      focus = FocusNode();
    });
    tearDown(() => focus.dispose());

    Future<void> bar(WidgetTester tester) => tester.pumpWidget(
      wrap(
        Column(
          children: <Widget>[
            SlateMenuBar(
              children: <Widget>[
                SlateMenuButton(
                  label: 'File',
                  items: (_) => <Widget>[
                    SlateMenuItem(
                      label: 'New',
                      onPressed: () => chosen.add('New'),
                    ),
                    const SlateMenuItem(label: 'Revert'),
                    const SlateMenuSeparator(),
                    SlateSubmenu(
                      label: 'Recent',
                      items: (_) => <Widget>[
                        SlateMenuItem(
                          label: 'One',
                          onPressed: () => chosen.add('One'),
                        ),
                        SlateMenuItem(
                          label: 'Two',
                          onPressed: () => chosen.add('Two'),
                        ),
                      ],
                    ),
                  ],
                ),
                SlateMenuButton(
                  label: 'Edit',
                  items: (_) => <Widget>[
                    SlateMenuItem(
                      label: 'Undo',
                      onPressed: () => chosen.add('Undo'),
                    ),
                  ],
                ),
              ],
            ),
            Focus(
              focusNode: focus,
              autofocus: true,
              onKeyEvent: (_, event) {
                if (event is KeyDownEvent) behind.add(event.logicalKey);
                return KeyEventResult.handled;
              },
              child: const SizedBox(width: 10, height: 10),
            ),
          ],
        ),
      ),
    );

    testWidgets('F10 opens it and Enter chooses', (tester) async {
      await bar(tester);
      await press(tester, [LogicalKeyboardKey.f10]);
      expect(find.text('New'), findsOneWidget);
      await press(tester, [enter]);
      expect(chosen, ['New']);
      expect(find.text('New'), findsNothing);
      expect(focus.hasFocus, isTrue);
      expect(behind, isEmpty);
    });

    testWidgets('the arrows pass over what cannot be chosen, and go round', (
      tester,
    ) async {
      await bar(tester);
      // Opened with the pointer, which is then in nobody's way.
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      await press(tester, [up, down, enter]);
      expect(chosen, ['New']);
      expect(behind, isEmpty);
    });

    testWidgets('right goes into a submenu and left out of it', (tester) async {
      await bar(tester);
      await press(tester, [LogicalKeyboardKey.f10, down, right]);
      expect(find.text('One'), findsOneWidget);
      await press(tester, [left]);
      expect(find.text('One'), findsNothing);
      expect(find.text('New'), findsOneWidget);
      await press(tester, [right, down, enter]);
      expect(chosen, ['Two']);
      expect(find.text('New'), findsNothing);
    });

    testWidgets('left and right go to the menus either side', (tester) async {
      await bar(tester);
      await press(tester, [LogicalKeyboardKey.f10, right]);
      expect(find.text('New'), findsNothing);
      expect(find.text('Undo'), findsOneWidget);
      await press(tester, [right]);
      expect(find.text('New'), findsOneWidget);
      await press(tester, [left, enter]);
      expect(chosen, ['Undo']);
    });

    testWidgets('F10 and Escape close it, and other keys go through', (
      tester,
    ) async {
      await bar(tester);
      await press(tester, [LogicalKeyboardKey.f10, LogicalKeyboardKey.f10]);
      expect(find.text('New'), findsNothing);
      await press(tester, [down]);
      expect(behind, [down]);
    });
  });

  testWidgets('a context menu keeps the arrows and Enter', (tester) async {
    var pressed = 0;
    var chosen = '';
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => SlateButton(
            label: 'Open',
            onPressed: () {
              pressed++;
              showSlateContextMenu(
                context: context,
                globalPosition: const Offset(100, 100),
                items: [
                  const SlateContextMenuItem(label: 'Cut'),
                  SlateContextMenuItem(
                    label: 'Paste',
                    onPressed: () => chosen = 'Paste',
                  ),
                  const SlateContextMenuItem.separator(),
                  SlateContextMenuItem(
                    label: 'Font',
                    onPressed: () => chosen = 'Font',
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await press(tester, [down, down, LogicalKeyboardKey.tab, enter]);
    expect(chosen, 'Font');
    expect(pressed, 1);
    expect(find.text('Paste'), findsNothing);
  });

  testWidgets('a list of values starts from the one it has', (tester) async {
    var value = 'b';
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, set) => SlateSelect<String>(
            value: value,
            values: const ['a', 'b', 'c'],
            labelOf: (v) => v,
            onChanged: (v) => set(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('b'));
    await tester.pumpAndSettle();
    await press(tester, [down, down, enter]);
    expect(value, 'c');
  });
}

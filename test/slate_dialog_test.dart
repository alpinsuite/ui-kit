import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

import 'slate_test_harness.dart';

void main() {
  group('SlateDialog', () {
    testWidgets('shows its title, body and actions', (tester) async {
      await tester.pumpWidget(
        wrap(
          SlateDialog(
            title: 'Resize Image',
            content: const Text('Body'),
            actions: <Widget>[
              SlateButton(label: 'Cancel', onPressed: () {}),
              SlateButton(
                label: 'Resize',
                onPressed: () {},
                kind: SlateButtonKind.primary,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Resize Image'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Resize'), findsOneWidget);
    });

    testWidgets('keeps its buttons in a window too short for it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(600, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrap(
          SlateDialog(
            title: 'Tall',
            content: const SizedBox(height: 900, child: Text('Body')),
            actions: <Widget>[SlateButton(label: 'Close', onPressed: () {})],
          ),
        ),
      );
      expect(tester.getRect(find.text('Close')).bottom, lessThan(300));
      final scrolls = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scrolls.position.maxScrollExtent, greaterThan(600));
    });

    testWidgets('draws itself as a popover, not a Material card', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SlateDialog(
            title: 'Title',
            content: SizedBox(),
            actions: <Widget>[],
          ),
        ),
      );

      // The shape, border and shadow are a menu's, so the two do not read as
      // coming from different applications.
      final dialog = tester.widget<Dialog>(find.byType(Dialog));
      expect(dialog.elevation, 0);
      expect(dialog.backgroundColor!.a, 0);

      final decoration = decorationOf(tester, find.byType(SlateDialog));
      expect(decoration.color, SlatePalette.dark.popover);
      expect(decoration.boxShadow, isNotEmpty);
    });

    testWidgets('separates title and actions with hairlines', (tester) async {
      await tester.pumpWidget(
        wrap(
          SlateDialog(
            title: 'Title',
            content: const Text('Body'),
            actions: <Widget>[SlateButton(label: 'OK', onPressed: () {})],
          ),
        ),
      );

      expect(find.byType(SlateSeparator), findsNWidgets(2));
    });

    testWidgets('honours its width', (tester) async {
      await tester.pumpWidget(
        wrap(
          const SlateDialog(
            title: 'Title',
            content: SizedBox(),
            actions: <Widget>[],
            width: 420,
          ),
        ),
      );

      // The Dialog wrapper fills the screen and centres its child, so the width
      // to measure is the panel's, not the widget's.
      expect(
        tester
            .getSize(
              find
                  .descendant(
                    of: find.byType(SlateDialog),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .width,
        420,
      );
    });

    testWidgets('works through showDialog, which is how it is used', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => SlateButton(
              label: 'Open',
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => SlateDialog(
                  title: 'Confirm',
                  content: const Text('Discard changes?'),
                  actions: <Widget>[
                    SlateButton(
                      label: 'Discard',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
    });
  });

  group('SlateLabeledField', () {
    testWidgets('puts the name above the field rather than in its border', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrap(
          SlateLabeledField(
            label: 'Width',
            child: SlateField(controller: controller, width: 120),
          ),
        ),
      );

      expect(find.text('Width'), findsOneWidget);
      // A floating label animates, overlaps the outline and costs vertical
      // space a compact dialog does not have.
      expect(
        tester.getTopLeft(find.text('Width')).dy,
        lessThan(tester.getTopLeft(find.byType(SlateField)).dy),
      );
    });
  });

  group('Enter', () {
    Future<void> open(WidgetTester tester, SlateDialog dialog) async {
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => SlateButton(
              label: 'Open',
              onPressed: () =>
                  showDialog<void>(context: context, builder: (_) => dialog),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    testWidgets('presses the primary action', (tester) async {
      var saved = 0;
      await open(
        tester,
        SlateDialog(
          title: 'T',
          content: const Text('b'),
          actions: <Widget>[
            SlateButton(label: 'Cancel', onPressed: () {}),
            SlateButton(
              label: 'Save',
              kind: SlateButtonKind.primary,
              onPressed: () => saved++,
            ),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(saved, 1);
    });

    testWidgets('belongs to a control that has been tabbed to', (tester) async {
      var cancelled = 0;
      var saved = 0;
      await open(
        tester,
        SlateDialog(
          title: 'T',
          content: const Text('b'),
          actions: <Widget>[
            SlateButton(label: 'Cancel', onPressed: () => cancelled++),
            SlateButton(
              label: 'Save',
              kind: SlateButtonKind.primary,
              onPressed: () => saved++,
            ),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((cancelled, saved), (1, 0));
    });

    for (final own in <bool>[false, true]) {
      testWidgets(
        own
            ? 'belongs to a field that has a use for it'
            : 'is passed on by a field that has none',
        (tester) async {
          var saved = 0;
          final text = TextEditingController();
          addTearDown(text.dispose);
          await open(
            tester,
            SlateDialog(
              title: 'T',
              content: SlateField(
                controller: text,
                autofocus: true,
                onSubmitted: own ? (_) {} : null,
              ),
              actions: <Widget>[
                SlateButton(
                  label: 'Save',
                  kind: SlateButtonKind.primary,
                  onPressed: () => saved++,
                ),
              ],
            ),
          );
          final field = tester.state<EditableTextState>(
            find.byType(EditableText),
          );
          expect(field.widget.focusNode.hasFocus, isTrue);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          expect(saved, own ? 0 : 1);
        },
      );
    }
  });

  testWidgets('a field is drawn at the height it is promised', (tester) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await tester.pumpWidget(wrap(SlateField(controller: text, width: 120)));
    // The box, not the widget: the widget was always the right size, with a
    // border half as tall drawn inside it.
    final box = tester.renderObject<RenderBox>(
      find.descendant(
        of: find.byType(InputDecorator),
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_BorderContainer',
        ),
      ),
    );
    expect(box.size.height, const SlateMetrics().fieldHeight);
  });

  testWidgets('three buttons with real labels do not overflow', (tester) async {
    // A dialog has a fixed width, and a Row of three buttons with words in
    // them does not always fit inside it. Overflow is silent in release and a
    // stripe of red in debug; neither is acceptable in the dialog that asks
    // whether to save before closing.
    await tester.pumpWidget(
      wrap(
        SlateDialog(
          title: 'Save before closing?',
          content: const Text('Everything since the last save will be lost.'),
          actions: <Widget>[
            SlateButton(label: 'Cancel', onPressed: () {}),
            SlateButton(label: "Don't save", onPressed: () {}),
            SlateButton(
              label: 'Save',
              kind: SlateButtonKind.primary,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text("Don't save"), findsOneWidget);
  });
}

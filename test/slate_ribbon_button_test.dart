import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

import 'slate_test_harness.dart';

Widget button({
  VoidCallback? onPressed,
  bool selected = false,
  String label = 'Bold',
  String? tooltip,
}) => SlateRibbonButton(
  icon: SlateIcons.bold,
  label: label,
  onPressed: onPressed,
  selected: selected,
  tooltip: tooltip,
);

/// The properties the button declares to a screen reader.
///
/// Read off the widget rather than the rendered tree: `getSemantics` walks up
/// to the nearest node, which under a bare button is the root.
SemanticsProperties propertiesFor(WidgetTester tester) {
  return tester
      .widget<Semantics>(
        find.descendant(
          of: find.byType(SlateRibbonButton),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.button == true,
          ),
        ),
      )
      .properties;
}

Color? iconColor(WidgetTester tester) =>
    tester.widget<SlateIcon>(find.byType(SlateIcon)).color;

Color? labelColor(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style?.color;

void main() {
  testWidgets('is exactly the height the metrics say', (tester) async {
    await tester.pumpWidget(wrap(button(onPressed: () {})));
    expect(
      tester.getSize(find.byType(SlateRibbonButton)).height,
      const SlateMetrics().ribbonButtonHeight,
    );
  });

  testWidgets('draws the label under the icon', (tester) async {
    await tester.pumpWidget(wrap(button(onPressed: () {})));

    expect(find.text('Bold'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Bold')).dy,
      greaterThan(tester.getCenter(find.byType(SlateIcon)).dy),
      reason: 'the label should sit under the glyph, not over it',
    );
  });

  testWidgets('reports a press', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(wrap(button(onPressed: () => pressed++)));

    await tester.tap(find.byType(SlateRibbonButton));
    await tester.pump();
    expect(pressed, 1);
  });

  testWidgets('the whole cell is the target, not just the glyph', (
    tester,
  ) async {
    var pressed = 0;
    await tester.pumpWidget(wrap(button(onPressed: () => pressed++)));

    final box = tester.getRect(find.byType(SlateRibbonButton));
    await tester.tapAt(Offset(box.left + 2, box.top + 2));
    expect(pressed, 1);
  });

  group('disabled', () {
    testWidgets('does not fire', (tester) async {
      await tester.pumpWidget(wrap(button()));

      await tester.tap(find.byType(SlateRibbonButton));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('draws itself dimmed, glyph and label alike', (tester) async {
      await tester.pumpWidget(wrap(button()));

      const palette = SlatePalette.dark;
      final dimmed = palette.inkDim.withValues(alpha: 0.4);
      expect(iconColor(tester), dimmed);
      expect(labelColor(tester, 'Bold'), dimmed);
    });

    testWidgets('says so to a screen reader', (tester) async {
      await tester.pumpWidget(wrap(button()));
      expect(propertiesFor(tester).enabled, isFalse);
    });

    testWidgets('does not light up under the pointer', (tester) async {
      await tester.pumpWidget(wrap(button()));
      await hover(tester, find.byType(SlateRibbonButton));

      final decoration = decorationOf(tester, find.byType(SlateRibbonButton));
      expect(decoration.color, const Color(0x00000000));
    });
  });

  group('selected', () {
    testWidgets('renders distinctly from an unselected one', (tester) async {
      await tester.pumpWidget(wrap(button(onPressed: () {}, selected: true)));

      const palette = SlatePalette.dark;
      expect(
        decorationOf(tester, find.byType(SlateRibbonButton)).color,
        palette.selected,
      );
      expect(iconColor(tester), palette.accent);
      expect(labelColor(tester, 'Bold'), palette.ink);
    });

    testWidgets('an unselected one is flat and dim', (tester) async {
      await tester.pumpWidget(wrap(button(onPressed: () {})));

      const palette = SlatePalette.dark;
      expect(
        decorationOf(tester, find.byType(SlateRibbonButton)).color,
        const Color(0x00000000),
      );
      expect(iconColor(tester), palette.inkDim);
      expect(labelColor(tester, 'Bold'), palette.inkDim);
    });

    testWidgets('is announced, not only drawn', (tester) async {
      await tester.pumpWidget(wrap(button(onPressed: () {}, selected: true)));
      expect(propertiesFor(tester).selected, isTrue);
    });
  });

  testWidgets('lights up under the pointer', (tester) async {
    await tester.pumpWidget(wrap(button(onPressed: () {})));
    await hover(tester, find.byType(SlateRibbonButton));

    expect(
      decorationOf(tester, find.byType(SlateRibbonButton)).color,
      SlatePalette.dark.hover,
    );
  });

  group('the name it announces', () {
    testWidgets('is the label when there is no tooltip', (tester) async {
      await tester.pumpWidget(wrap(button(onPressed: () {})));
      expect(propertiesFor(tester).label, 'Bold');
    });

    testWidgets('is the tooltip when there is one', (tester) async {
      // The tooltip is the longer explanation, and it is the more useful of
      // the two to somebody who cannot see the glyph.
      await tester.pumpWidget(
        wrap(button(onPressed: () {}, tooltip: 'Bold (Ctrl+B)')),
      );
      expect(propertiesFor(tester).label, 'Bold (Ctrl+B)');
      expect(find.byTooltip('Bold (Ctrl+B)'), findsOneWidget);
    });

    testWidgets('no tooltip means no Tooltip widget at all', (tester) async {
      await tester.pumpWidget(wrap(button(onPressed: () {})));
      expect(
        find.descendant(
          of: find.byType(SlateRibbonButton),
          matching: find.byType(Tooltip),
        ),
        findsNothing,
      );
    });
  });

  group('the width the metrics say', () {
    testWidgets('a long label stops at the maximum', (tester) async {
      // A group is a row of cells of comparable width. One verbose command
      // must ellipsise rather than push everything beside it across the band.
      await tester.pumpWidget(
        wrap(
          button(
            onPressed: () {},
            label: 'Clear all formatting from the selection',
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(SlateRibbonButton)).width,
        const SlateMetrics().ribbonButtonMaxWidth,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a one-word label is held to the minimum', (tester) async {
      await tester.pumpWidget(wrap(button(onPressed: () {}, label: 'A')));

      expect(
        tester.getSize(find.byType(SlateRibbonButton)).width,
        const SlateMetrics().ribbonButtonMinWidth,
      );
    });

    testWidgets('both follow the theme rather than a literal', (tester) async {
      const metrics = SlateMetrics(
        ribbonButtonMinWidth: 70,
        ribbonButtonMaxWidth: 140,
      );
      await tester.pumpWidget(
        wrap(
          button(
            onPressed: () {},
            label: 'Clear all formatting from the selection',
          ),
          theme: const SlateThemeData.dark(metrics: metrics),
        ),
      );

      expect(tester.getSize(find.byType(SlateRibbonButton)).width, 140);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

import 'slate_test_harness.dart';

Widget build({
  VoidCallback? onPressed,
  List<Widget>? menuChildren,
  String label = 'Paste',
  String? tooltip,
  String? menuTooltip,
  bool selected = false,
  SlateThemeData theme = const SlateThemeData.dark(),
}) => wrap(
  SlateRibbonSplitButton(
    icon: SlateIcons.paste,
    label: label,
    tooltip: tooltip,
    menuTooltip: menuTooltip,
    selected: selected,
    onPressed: onPressed,
    menuChildren:
        menuChildren ??
        <Widget>[
          SlateButton(label: 'Paste Special', onPressed: () {}),
          SlateButton(label: 'Keep Text Only', onPressed: () {}),
        ],
  ),
  theme: theme,
);

/// The glyph half is the command's own icon; the chevron is the other one.
Finder actionGlyph() => find.byType(SlateIcon).first;
Finder chevron() => find.byType(SlateIcon).last;

/// The decoration of the half that draws [finder].
BoxDecoration halfBehind(WidgetTester tester, Finder finder) {
  return tester
          .widgetList<Container>(
            find.ancestor(of: finder, matching: find.byType(Container)),
          )
          .first
          .decoration!
      as BoxDecoration;
}

SemanticsProperties propertiesFor(WidgetTester tester, String label) {
  return tester
      .widget<Semantics>(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.label == label &&
              w.properties.button == true,
        ),
      )
      .properties;
}

void main() {
  group('the two halves', () {
    testWidgets('the glyph fires the action and does not open the list', (
      tester,
    ) async {
      // The whole point: the common case costs one click and never shows the
      // alternatives.
      var pressed = 0;
      await tester.pumpWidget(build(onPressed: () => pressed++));

      await tester.tap(actionGlyph());
      await tester.pumpAndSettle();

      expect(pressed, 1);
      expect(find.text('Paste Special'), findsNothing);
    });

    testWidgets('the label and chevron open the list and do not fire', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(build(onPressed: () => pressed++));

      await tester.tap(chevron());
      await tester.pumpAndSettle();

      expect(pressed, 0);
      expect(find.text('Paste Special'), findsOneWidget);
      expect(find.text('Keep Text Only'), findsOneWidget);
    });

    testWidgets('tapping the label opens the list, not just the chevron', (
      tester,
    ) async {
      // The lower half is one target. A menu you can only reach by hitting a
      // ten-pixel chevron is a menu most people never find.
      var pressed = 0;
      await tester.pumpWidget(build(onPressed: () => pressed++));

      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();

      expect(pressed, 0);
      expect(find.text('Paste Special'), findsOneWidget);
    });

    testWidgets('a disabled action still opens its list', (tester) async {
      // A paste command with an empty clipboard has nothing to paste and still
      // has alternatives worth reading, so the halves disable separately.
      await tester.pumpWidget(build(onPressed: null));

      await tester.tap(chevron());
      await tester.pumpAndSettle();

      expect(find.text('Paste Special'), findsOneWidget);
    });

    testWidgets('a disabled glyph swallows its tap rather than opening', (
      tester,
    ) async {
      // The half is dead, not transparent: a press must not fall through to
      // the menu half or to whatever is behind the cell.
      await tester.pumpWidget(build(onPressed: null));

      await tester.tap(actionGlyph());
      await tester.pumpAndSettle();

      expect(find.text('Paste Special'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a disabled action is drawn dimmed and the menu half is not', (
      tester,
    ) async {
      await tester.pumpWidget(build(onPressed: null));

      const palette = SlatePalette.dark;
      expect(
        tester.widget<SlateIcon>(actionGlyph()).color,
        palette.inkDim.withValues(alpha: 0.4),
      );
      expect(tester.widget<SlateIcon>(chevron()).color, palette.inkDim);
    });
  });

  group('only the half under the pointer lights', () {
    testWidgets('hovering the glyph lights the action half alone', (
      tester,
    ) async {
      await tester.pumpWidget(build(onPressed: () {}));
      await hover(tester, actionGlyph());

      const palette = SlatePalette.dark;
      expect(halfBehind(tester, actionGlyph()).color, palette.hover);
      expect(halfBehind(tester, chevron()).color, const Color(0x00000000));
    });

    testWidgets('hovering the chevron lights the menu half alone', (
      tester,
    ) async {
      await tester.pumpWidget(build(onPressed: () {}));
      await hover(tester, chevron());

      const palette = SlatePalette.dark;
      expect(halfBehind(tester, chevron()).color, palette.hover);
      expect(halfBehind(tester, actionGlyph()).color, const Color(0x00000000));
    });

    testWidgets('a disabled action half does not light', (tester) async {
      await tester.pumpWidget(build(onPressed: null));
      await hover(tester, actionGlyph());

      expect(halfBehind(tester, actionGlyph()).color, const Color(0x00000000));
    });
  });

  group('with no list at all', () {
    testWidgets('draws no chevron', (tester) async {
      await tester.pumpWidget(
        build(onPressed: () {}, menuChildren: const <Widget>[]),
      );

      // The command's own glyph and nothing else.
      expect(find.byType(SlateIcon), findsOneWidget);
    });

    testWidgets('the whole cell is the action, label included', (tester) async {
      // Rather than a live top half over a dead bottom one.
      var pressed = 0;
      await tester.pumpWidget(
        build(onPressed: () => pressed++, menuChildren: const <Widget>[]),
      );

      await tester.tap(find.text('Paste'));
      await tester.pump();

      expect(pressed, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('the cell', () {
    testWidgets('is exactly the height the metrics say', (tester) async {
      await tester.pumpWidget(build(onPressed: () {}));
      expect(
        tester.getSize(find.byType(SlateRibbonSplitButton)).height,
        const SlateMetrics().ribbonButtonHeight,
      );
    });

    testWidgets('splits across the cell where the metrics say', (tester) async {
      await tester.pumpWidget(build(onPressed: () {}));

      const metrics = SlateMetrics();
      final cell = tester.getRect(find.byType(SlateRibbonSplitButton));
      // The glyph sits in the upper half, the chevron in the lower one, and the
      // seam is where the metric puts it.
      expect(
        tester.getCenter(actionGlyph()).dy,
        lessThan(cell.top + metrics.ribbonSplitActionHeight),
      );
      expect(
        tester.getCenter(chevron()).dy,
        greaterThan(cell.top + metrics.ribbonSplitActionHeight),
      );
    });

    testWidgets('both halves are the same width', (tester) async {
      // Or the seam between them is a step rather than a seam.
      await tester.pumpWidget(build(onPressed: () {}));

      final action = tester.getRect(
        find
            .ancestor(of: actionGlyph(), matching: find.byType(Container))
            .first,
      );
      final menu = tester.getRect(
        find.ancestor(of: chevron(), matching: find.byType(Container)).first,
      );
      expect(action.width, menu.width);
      expect(action.left, menu.left);
    });

    testWidgets('a long label stops at the maximum width', (tester) async {
      await tester.pumpWidget(
        build(
          onPressed: () {},
          label: 'Paste keeping only the text and none of the formatting',
        ),
      );

      expect(
        tester.getSize(find.byType(SlateRibbonSplitButton)).width,
        const SlateMetrics().ribbonButtonMaxWidth,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a short label is held to the minimum width', (tester) async {
      await tester.pumpWidget(build(onPressed: () {}, label: 'A'));

      expect(
        tester.getSize(find.byType(SlateRibbonSplitButton)).width,
        const SlateMetrics().ribbonButtonMinWidth,
      );
    });

    testWidgets('the widths follow the theme rather than a literal', (
      tester,
    ) async {
      // The regression the plain ribbon button was caught by: an alignment on
      // the Container makes a box take the largest size its constraints allow,
      // and the test asserting a literal was measuring the bug.
      await tester.pumpWidget(
        build(
          onPressed: () {},
          label: 'Paste keeping only the text',
          theme: const SlateThemeData.dark(
            metrics: SlateMetrics(
              ribbonButtonMinWidth: 70,
              ribbonButtonMaxWidth: 140,
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(SlateRibbonSplitButton)).width, 140);
    });
  });

  group('what it announces', () {
    testWidgets('two controls, not one', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        build(
          onPressed: () {},
          tooltip: 'Paste (Ctrl+V)',
          menuTooltip: 'Paste options',
        ),
      );

      expect(propertiesFor(tester, 'Paste (Ctrl+V)').enabled, isTrue);
      expect(propertiesFor(tester, 'Paste options').enabled, isTrue);
      handle.dispose();
    });

    testWidgets('the label stands in when there is no tooltip', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(build(onPressed: () {}));

      expect(find.bySemanticsLabel('Paste'), findsWidgets);
      handle.dispose();
    });

    testWidgets('a disabled action says so, and the menu half does not', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        build(onPressed: null, tooltip: 'Paste', menuTooltip: 'Paste options'),
      );

      expect(propertiesFor(tester, 'Paste').enabled, isFalse);
      expect(propertiesFor(tester, 'Paste options').enabled, isTrue);
      handle.dispose();
    });
  });

  testWidgets('selected draws the glyph in the accent', (tester) async {
    await tester.pumpWidget(build(onPressed: () {}, selected: true));

    expect(
      tester.widget<SlateIcon>(actionGlyph()).color,
      SlatePalette.dark.accent,
    );
  });

  testWidgets('each half is its own focus stop, and a disabled one is not', (
    tester,
  ) async {
    // Band controls are a stop each, unlike the tab strip above them, which is
    // one stop with the arrows moving inside it.
    await tester.pumpWidget(build(onPressed: () {}));
    expect(focusStopsIn(tester, find.byType(SlateRibbonSplitButton)), 2);

    await tester.pumpWidget(build(onPressed: null));
    expect(focusStopsIn(tester, find.byType(SlateRibbonSplitButton)), 1);
  });
}

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

import 'slate_test_harness.dart';

List<SlateRibbonTab> tabs() => <SlateRibbonTab>[
  SlateRibbonTab(
    id: 'home',
    label: 'Home',
    body: (_) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SlateRibbonGroup(
          caption: 'Font',
          children: <Widget>[
            SlateRibbonButton(
              icon: SlateIcons.bold,
              label: 'Bold',
              onPressed: () {},
            ),
          ],
        ),
      ],
    ),
  ),
  SlateRibbonTab(
    id: 'insert',
    label: 'Insert',
    body: (_) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SlateRibbonGroup(
          caption: 'Tables',
          children: <Widget>[
            SlateRibbonButton(
              icon: SlateIcons.table,
              label: 'Table',
              onPressed: () {},
            ),
          ],
        ),
      ],
    ),
  ),
];

Widget ribbon({
  String? selected = 'home',
  ValueChanged<String>? onSelected,
  List<Widget> trailing = const <Widget>[],
}) => SlateRibbon(
  tabs: tabs(),
  selectedId: selected,
  onSelected: onSelected ?? (_) {},
  trailing: trailing,
);

/// The tab strip's scrollable, and the band's, in the order they are built.
ScrollableState _scrollable(WidgetTester tester, int index) =>
    tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SlateRibbon),
            matching: find.byType(Scrollable),
          )
          .at(index),
    );

ScrollableState strip(WidgetTester tester) => _scrollable(tester, 0);
ScrollableState band(WidgetTester tester) => _scrollable(tester, 1);

/// A point inside the band rather than up in the tab strip.
Offset inTheBand(WidgetTester tester) {
  final rect = tester.getRect(find.byType(SlateRibbon));
  return Offset(rect.left + 20, rect.top + const SlateMetrics().tabHeight + 30);
}

/// The properties a tab declares to a screen reader.
SemanticsProperties tabPropertiesFor(WidgetTester tester, String label) {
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
  group('SlateRibbonGroup', () {
    testWidgets('draws its caption', (tester) async {
      await tester.pumpWidget(
        wrap(
          SlateRibbonGroup(
            caption: 'Paragraph',
            children: <Widget>[
              SlateRibbonButton(
                icon: SlateIcons.alignLeft,
                label: 'Left',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('Paragraph'), findsOneWidget);
    });

    testWidgets('puts the caption under the controls, not over them', (
      tester,
    ) async {
      // A caption on top would push every group's first row down by the height
      // of a word, and the commands would stop sharing a reading line.
      await tester.pumpWidget(
        wrap(
          SlateRibbonGroup(
            caption: 'Paragraph',
            children: <Widget>[
              SlateRibbonButton(
                icon: SlateIcons.alignLeft,
                label: 'Left',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getCenter(find.text('Paragraph')).dy,
        greaterThan(tester.getCenter(find.text('Left')).dy),
      );
    });

    testWidgets('uses the theme heading style for the caption', (tester) async {
      await tester.pumpWidget(
        wrap(const SlateRibbonGroup(caption: 'Styles', children: <Widget>[])),
      );

      const theme = SlateThemeData.dark();
      final style = tester.widget<Text>(find.text('Styles')).style;
      expect(style?.color, theme.sectionStyle.color);
      expect(style?.fontWeight, theme.sectionStyle.fontWeight);
      expect(style?.fontSize, theme.sectionStyle.fontSize);
    });

    testWidgets('is exactly the band height, whatever it holds', (
      tester,
    ) async {
      // The group is the thing that fills the band, so it cannot be sized by
      // its tallest child: a group of small controls would sit short and the
      // captions across the ribbon would stop lining up.
      await tester.pumpWidget(
        wrap(const SlateRibbonGroup(caption: 'Empty', children: <Widget>[])),
      );

      expect(
        tester.getSize(find.byType(SlateRibbonGroup)).height,
        const SlateMetrics().ribbonHeight,
      );
    });

    testWidgets('carries a hairline on its trailing edge', (tester) async {
      await tester.pumpWidget(
        wrap(const SlateRibbonGroup(caption: 'Empty', children: <Widget>[])),
      );

      final rule = find.descendant(
        of: find.byType(SlateRibbonGroup),
        matching: find.byType(SlateSeparator),
      );
      expect(rule, findsOneWidget);
      // The regression this exists for: a vertical SlateSeparator is a
      // Container with a width and no height, which sizes itself to nothing
      // unless something above it says how tall the rule is.
      expect(tester.getSize(rule).height, greaterThan(0));
      expect(
        tester.getCenter(rule).dx,
        greaterThan(tester.getCenter(find.text('Empty')).dx),
      );
    });
  });

  group('SlateRibbon', () {
    testWidgets('is the tab strip plus the band', (tester) async {
      await tester.pumpWidget(wrap(ribbon()));

      const metrics = SlateMetrics();
      expect(
        tester.getSize(find.byType(SlateRibbon)).height,
        metrics.tabHeight + metrics.ribbonHeight,
      );
    });

    testWidgets('shows the selected tab and not the others', (tester) async {
      await tester.pumpWidget(wrap(ribbon()));

      expect(find.text('Font'), findsOneWidget);
      expect(find.text('Bold'), findsOneWidget);
      expect(find.text('Tables'), findsNothing);
      expect(find.text('Table'), findsNothing);
    });

    testWidgets('changing the selection swaps the body', (tester) async {
      await tester.pumpWidget(wrap(ribbon(selected: 'insert')));

      expect(find.text('Tables'), findsOneWidget);
      expect(find.text('Font'), findsNothing);
    });

    testWidgets('every tab is named whichever one is showing', (tester) async {
      // The strip is the whole map of the command surface. A tab whose name
      // appears only once it is selected is one nobody can find.
      await tester.pumpWidget(wrap(ribbon()));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Insert'), findsOneWidget);
    });

    testWidgets('reports the id that was clicked', (tester) async {
      final clicked = <String>[];
      await tester.pumpWidget(wrap(ribbon(onSelected: clicked.add)));

      await tester.tap(find.text('Insert'));
      await tester.pump();
      expect(clicked, <String>['insert']);
    });

    testWidgets('a click reports at once rather than waiting for a pair', (
      tester,
    ) async {
      // The document tab strip counts double clicks to pin a preview tab, and
      // pays a timer for it. A command tab has nothing to pin, so a single
      // pump is enough here — if this ever needs pumpAndSettle, the pair timer
      // has been copied across.
      final clicked = <String>[];
      await tester.pumpWidget(wrap(ribbon(onSelected: clicked.add)));

      await tester.tap(find.text('Insert'));
      await tester.pump();
      await tester.tap(find.text('Insert'));
      await tester.pump();
      expect(clicked, <String>['insert', 'insert']);
    });

    testWidgets('marks the selected tab, and says so', (tester) async {
      await tester.pumpWidget(wrap(ribbon()));

      expect(tabPropertiesFor(tester, 'Home').selected, isTrue);
      expect(tabPropertiesFor(tester, 'Insert').selected, isFalse);

      const palette = SlatePalette.dark;
      expect(tester.widget<Text>(find.text('Home')).style?.color, palette.ink);
      expect(
        tester.widget<Text>(find.text('Insert')).style?.color,
        palette.inkDim,
      );
    });

    testWidgets('an unknown selection shows an empty band', (tester) async {
      // A band rebuilt against a changed tab list reaches this, and throwing
      // there loses the window rather than a tab.
      await tester.pumpWidget(wrap(ribbon(selected: 'nothing')));

      expect(tester.takeException(), isNull);
      expect(find.text('Font'), findsNothing);
      expect(find.text('Tables'), findsNothing);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('a null selection shows an empty band too', (tester) async {
      await tester.pumpWidget(wrap(ribbon(selected: null)));

      expect(tester.takeException(), isNull);
      expect(find.text('Font'), findsNothing);
    });

    testWidgets('trailing controls sit at the end of the strip', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ribbon(
            trailing: <Widget>[
              SlateIconButton(
                icon: SlateIcons.chevronUp,
                onPressed: () {},
                tooltip: 'Collapse',
              ),
            ],
          ),
        ),
      );

      expect(find.byTooltip('Collapse'), findsOneWidget);
      expect(
        tester.getCenter(find.byTooltip('Collapse')).dx,
        greaterThan(tester.getCenter(find.text('Insert')).dx),
      );
      final top = tester.getRect(find.byType(SlateRibbon)).top;
      expect(
        tester.getCenter(find.byTooltip('Collapse')).dy,
        lessThan(top + const SlateMetrics().tabHeight),
        reason: 'trailing controls belong in the strip, not in the band',
      );
    });

    testWidgets('draws no shadow anywhere', (tester) async {
      // A band is *in* the window. The shadow vocabulary is scoped to things
      // that float over it — menus, popovers, dialogs — and a bar that borrows
      // it reads as a floating card that will not move.
      await tester.pumpWidget(wrap(ribbon()));

      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(SlateRibbon),
          matching: find.byType(Container),
        ),
      );
      expect(containers, isNotEmpty);
      for (final container in containers) {
        for (final decoration in <Decoration?>[
          container.decoration,
          container.foregroundDecoration,
        ]) {
          if (decoration is BoxDecoration) {
            expect(decoration.boxShadow ?? const <BoxShadow>[], isEmpty);
          }
        }
      }
    });

    group('a band narrower than its commands', () {
      // Rather than dropping the last group off the edge, which is the one
      // thing a command surface must never do. What makes that real on desktop
      // is two overridden defaults, so these press on the behaviour rather
      // than on the presence of a scroll view.

      Widget narrow() => SizedBox(
        width: 40,
        child: SlateRibbon(
          tabs: tabs(),
          selectedId: 'home',
          onSelected: (_) {},
        ),
      );

      testWidgets('has somewhere to scroll to', (tester) async {
        await tester.pumpWidget(wrap(narrow()));

        expect(tester.takeException(), isNull);
        expect(band(tester).position.maxScrollExtent, greaterThan(0));
        expect(strip(tester).position.maxScrollExtent, greaterThan(0));
      });

      testWidgets('can be dragged there with a mouse', (tester) async {
        // The default ScrollBehavior on desktop leaves the mouse out of its
        // drag devices, and without the override this moves nothing at all.
        await tester.pumpWidget(wrap(narrow()));
        expect(band(tester).position.pixels, 0);

        await tester.dragFrom(
          inTheBand(tester),
          const Offset(-30, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();

        expect(band(tester).position.pixels, greaterThan(0));
      });

      testWidgets('can be reached with the wheel a mouse actually has', (
        tester,
      ) async {
        // A horizontal Scrollable reads the horizontal component of a scroll
        // and ignores the vertical one, so an unassisted vertical wheel over a
        // band does nothing.
        await tester.pumpWidget(wrap(narrow()));

        final pointer = TestPointer(1, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(pointer.hover(inTheBand(tester)));
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
        await tester.pump();

        expect(band(tester).position.pixels, greaterThan(0));
      });

      testWidgets('a horizontal wheel is not counted twice', (tester) async {
        // The Scrollable already handles that one; handling it again in the
        // Listener above would move the band two notches per notch.
        await tester.pumpWidget(wrap(narrow()));

        final pointer = TestPointer(1, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(pointer.hover(inTheBand(tester)));
        await tester.sendEventToBinding(pointer.scroll(const Offset(20, 0)));
        await tester.pump();

        expect(band(tester).position.pixels, 20);
      });

      testWidgets('shows a scrollbar to say the rest is there', (tester) async {
        await tester.pumpWidget(wrap(narrow()));

        expect(
          find.descendant(
            of: find.byType(SlateRibbon),
            matching: find.byType(SlateScrollbar),
          ),
          findsOneWidget,
        );
      });

      testWidgets('the scrollbar does not shorten the band', (tester) async {
        // It is laid over the band, not under it. A bar taking its thickness
        // out of the layout would shorten every group by that much whether or
        // not there was anything to scroll.
        await tester.pumpWidget(wrap(narrow()));

        const metrics = SlateMetrics();
        expect(
          tester.getSize(find.byType(SlateRibbon)).height,
          metrics.tabHeight + metrics.ribbonHeight,
        );
      });

      testWidgets('a new tab opens at its first group', (tester) async {
        await tester.pumpWidget(wrap(narrow()));
        await tester.dragFrom(
          inTheBand(tester),
          const Offset(-30, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(band(tester).position.pixels, greaterThan(0));

        await tester.pumpWidget(
          wrap(
            SizedBox(
              width: 40,
              child: SlateRibbon(
                tabs: tabs(),
                selectedId: 'insert',
                onSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(band(tester).position.pixels, 0);
      });
    });
  });

  testWidgets('a group draws its trailing rule, and can be told not to', (
    tester,
  ) async {
    Future<void> pumpGroup({required bool rule}) => tester.pumpWidget(
      wrap(
        SlateRibbonGroup(
          caption: 'Font',
          trailingRule: rule,
          children: const <Widget>[SizedBox(width: 20)],
        ),
      ),
    );

    await pumpGroup(rule: true);
    expect(
      find.descendant(
        of: find.byType(SlateRibbonGroup),
        matching: find.byType(SlateSeparator),
      ),
      findsOneWidget,
    );

    // The last group in a band has nothing to be separated from: a rule there
    // ends the band against empty space rather than dividing it.
    await pumpGroup(rule: false);
    expect(
      find.descendant(
        of: find.byType(SlateRibbonGroup),
        matching: find.byType(SlateSeparator),
      ),
      findsNothing,
    );
  });
}

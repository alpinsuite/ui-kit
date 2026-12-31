import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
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
  bool collapsed = false,
}) => SlateRibbon(
  tabs: tabs(),
  selectedId: selected,
  onSelected: onSelected ?? (_) {},
  trailing: trailing,
  collapsed: collapsed,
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
              w.properties.role == SemanticsRole.tab,
        ),
      )
      .properties;
}

/// What the caller believes is selected, and everything the ribbon has reported.
class Selection {
  Selection(this.value);

  String value;
  final List<String> log = <String>[];
}

/// A ribbon of [ids] between two ordinary buttons, wired to a real selection.
///
/// The sentinels are the point: a test that only looks inside the strip cannot
/// see the finding this exists for, which is how many stops the strip puts
/// between the thing above it and the thing below.
Widget keyboardHost(
  Selection selection, {
  List<String> ids = const <String>['a', 'b', 'c', 'd'],
}) => StatefulBuilder(
  builder: (BuildContext context, StateSetter setState) => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      SlateButton(label: 'Before', onPressed: () {}),
      SlateRibbon(
        tabs: <SlateRibbonTab>[
          for (final id in ids)
            SlateRibbonTab(
              id: id,
              label: id.toUpperCase(),
              // Empty, so the only stops in play are the strip's own. How a
              // keyboard user gets past the band's controls is a separate
              // question with a design decision in it.
              body: (_) => const SizedBox.shrink(),
            ),
        ],
        selectedId: selection.value,
        onSelected: (String id) => setState(() {
          selection.value = id;
          selection.log.add(id);
        }),
      ),
      SlateButton(label: 'After', onPressed: () {}),
    ],
  ),
);

/// The label inside whatever currently holds primary focus.
///
/// Read off the real focus manager rather than off the widget tree. A test that
/// asserts a Focus widget exists proves only that one was built — this project
/// has shipped that mistake twice — and the question here is where focus
/// actually went.
String? focusedLabel(WidgetTester tester) {
  final context = tester.binding.focusManager.primaryFocus?.context;
  if (context == null) return null;

  final found = <String>[];
  void visit(Element element) {
    final widget = element.widget;
    if (widget is Text && widget.data != null) found.add(widget.data!);
    element.visitChildren(visit);
  }

  (context as Element).visitChildren(visit);
  return found.isEmpty ? null : found.first;
}

/// Presses Tab [times] and reports where focus landed after each press.
Future<List<String?>> tabThrough(WidgetTester tester, int times) async {
  final stops = <String?>[];
  for (var i = 0; i < times; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    stops.add(focusedLabel(tester));
  }
  return stops;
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

    group('the dialog launcher', () {
      Widget group({SlateRibbonLauncher? launcher, String caption = 'Font'}) =>
          SlateRibbonGroup(
            caption: caption,
            launcher: launcher,
            children: <Widget>[
              SlateRibbonButton(
                icon: SlateIcons.bold,
                label: 'Bold',
                onPressed: () {},
              ),
              SlateRibbonButton(
                icon: SlateIcons.italic,
                label: 'Italic',
                onPressed: () {},
              ),
            ],
          );

      SlateRibbonLauncher live() =>
          SlateRibbonLauncher(tooltip: 'Font options', onPressed: () {});

      testWidgets('is absent unless the group is given one', (tester) async {
        await tester.pumpWidget(wrap(group()));

        expect(find.byTooltip('Font options'), findsNothing);
        // The commands' own glyphs and nothing else.
        expect(find.byType(SlateIcon), findsNWidgets(2));
      });

      testWidgets('fires when pressed', (tester) async {
        var opened = 0;
        await tester.pumpWidget(
          wrap(
            group(
              launcher: SlateRibbonLauncher(
                tooltip: 'Font options',
                onPressed: () => opened++,
              ),
            ),
          ),
        );

        await tester.tap(find.byTooltip('Font options'));
        await tester.pump();
        expect(opened, 1);
      });

      testWidgets('is a focus stop, and a disabled one is not', (tester) async {
        // A launcher is a band control, and band controls are a stop each --
        // unlike the tab strip above them, which is one stop with the arrows
        // moving inside it.
        // Two commands, so two stops before the launcher is added at all.
        await tester.pumpWidget(wrap(group()));
        expect(focusStopsIn(tester, find.byType(SlateRibbonGroup)), 2);

        await tester.pumpWidget(wrap(group(launcher: live())));
        expect(
          focusStopsIn(tester, find.byType(SlateRibbonGroup)),
          3,
          reason: 'the launcher was not reachable by keyboard',
        );

        await tester.pumpWidget(
          wrap(
            group(
              launcher: const SlateRibbonLauncher(
                tooltip: 'Font options',
                onPressed: null,
              ),
            ),
          ),
        );
        expect(
          focusStopsIn(tester, find.byType(SlateRibbonGroup)),
          2,
          reason: 'a disabled launcher was still a tab stop',
        );
      });

      testWidgets('null disables it without firing', (tester) async {
        await tester.pumpWidget(
          wrap(
            group(
              launcher: const SlateRibbonLauncher(
                tooltip: 'Font options',
                onPressed: null,
              ),
            ),
          ),
        );

        // Still drawn, and still named: a dialog that cannot be opened yet is a
        // real state, and hiding the launcher instead moves the caption of a
        // group between two openings of the same document.
        expect(find.byTooltip('Font options'), findsOneWidget);

        await tester.tap(find.byTooltip('Font options'));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });

      testWidgets('a disabled launcher is drawn dimmed', (tester) async {
        await tester.pumpWidget(
          wrap(
            group(
              launcher: const SlateRibbonLauncher(
                tooltip: 'Font options',
                onPressed: null,
              ),
            ),
          ),
        );

        final glyph = tester.widget<SlateIcon>(find.byType(SlateIcon).last);
        expect(glyph.color, SlatePalette.dark.inkDim.withValues(alpha: 0.4));
      });

      testWidgets('does not move the caption or change the height', (
        tester,
      ) async {
        // The finding this exists for. A row of [caption, launcher] shifts
        // every captioned group left by half a launcher, so a band of them
        // stops reading along one line.
        await tester.pumpWidget(wrap(group()));
        final bare = tester.getRect(find.byType(SlateRibbonGroup));
        final bareCaption = tester.getCenter(find.text('Font')).dx - bare.left;

        for (final launcher in <SlateRibbonLauncher>[
          SlateRibbonLauncher(tooltip: 'Font options', onPressed: () {}),
          const SlateRibbonLauncher(tooltip: 'Font options', onPressed: null),
        ]) {
          await tester.pumpWidget(wrap(group(launcher: launcher)));
          final withOne = tester.getRect(find.byType(SlateRibbonGroup));

          expect(withOne.size, bare.size);
          expect(
            tester.getCenter(find.text('Font')).dx - withOne.left,
            bareCaption,
          );
        }
      });

      testWidgets('sits in the caption row at the trailing end', (
        tester,
      ) async {
        await tester.pumpWidget(wrap(group(launcher: live())));

        final box = tester.getRect(find.byTooltip('Font options'));
        final caption = tester.getRect(find.text('Font'));
        final command = tester.getRect(find.text('Bold'));

        expect(box.center.dx, greaterThan(caption.center.dx));
        expect(box.top, greaterThan(command.bottom));
        // Inside the row it was given, not spilling out of it.
        expect(
          box.height,
          lessThanOrEqualTo(const SlateMetrics().ribbonCaptionHeight),
        );
      });

      testWidgets('the caption never runs under it, however long it is', (
        tester,
      ) async {
        // The regression this exists for, and it took a render to see: with the
        // launcher simply laid over the group, a caption wider than the
        // commands was sized by nothing but itself, so the launcher landed on
        // top of its last few characters.
        for (final caption in <String>['Font', 'Paragraph and spacing']) {
          await tester.pumpWidget(
            wrap(group(launcher: live(), caption: caption)),
          );

          final box = tester.getRect(find.byTooltip('Font options'));
          final text = tester.getRect(find.text(caption));
          expect(
            text.right,
            lessThanOrEqualTo(box.left),
            reason: 'the caption "\$caption" ran under the launcher',
          );
        }
      });

      testWidgets('a caption wider than the commands is given the room', (
        tester,
      ) async {
        // It has to be: the group now holds both. The groups that do not need
        // it -- nearly all of them, since the commands are usually wider -- do
        // not change size, which the test above this one pins.
        const caption = 'Paragraph and spacing';
        await tester.pumpWidget(wrap(group(caption: caption)));
        final bare = tester.getSize(find.byType(SlateRibbonGroup)).width;

        await tester.pumpWidget(
          wrap(group(launcher: live(), caption: caption)),
        );

        expect(
          tester.getSize(find.byType(SlateRibbonGroup)).width,
          greaterThan(bare),
        );
      });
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

    group('the keyboard', () {
      // A roving tabindex: the strip is one stop, Tab enters it at the selected
      // tab, the arrows move within it, and Tab again leaves it. Every test
      // here drives real keys and reads the real focus manager.

      testWidgets('Tab enters the strip at the selected tab, not the first', (
        tester,
      ) async {
        final selection = Selection('c');
        await tester.pumpWidget(wrap(keyboardHost(selection)));

        expect(await tabThrough(tester, 1), <String?>['Before']);
        expect(await tabThrough(tester, 1), <String?>['C']);
      });

      testWidgets('the strip is exactly one tab stop', (tester) async {
        // The finding this exists for: every tab its own stop put the whole
        // command surface between the window furniture and the document. Four
        // tabs, and the run from Before to After passes through one of them.
        final selection = Selection('c');
        await tester.pumpWidget(wrap(keyboardHost(selection)));

        expect(await tabThrough(tester, 4), <String?>[
          'Before',
          'C',
          'After',
          'Before',
        ]);
      });

      testWidgets(
        'Tab out of the strip leaves it rather than moving along it',
        (tester) async {
          final selection = Selection('a');
          await tester.pumpWidget(wrap(keyboardHost(selection)));

          await tabThrough(tester, 2);
          expect(focusedLabel(tester), 'A');

          expect(await tabThrough(tester, 1), <String?>['After']);
          expect(selection.value, 'a', reason: 'tabbing out changed the tab');
        },
      );

      testWidgets('the stop moves with the selection', (tester) async {
        // The roving half of a roving tabindex. Arrow onto the last tab, then
        // Tab: it has to leave the strip, which it only does if the stop moved
        // off the tab that used to hold it.
        final selection = Selection('a');
        await tester.pumpWidget(wrap(keyboardHost(selection)));

        await tabThrough(tester, 2);
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        expect(focusedLabel(tester), 'D');

        expect(await tabThrough(tester, 1), <String?>['After']);
      });

      testWidgets('Right selects the next tab and takes focus with it', (
        tester,
      ) async {
        // Selecting on arrow rather than moving focus and waiting for Enter is
        // Word's behaviour, and it is safe here because visiting a ribbon tab
        // swaps the band and changes no document.
        final selection = Selection('a');
        await tester.pumpWidget(wrap(keyboardHost(selection)));
        await tabThrough(tester, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();

        expect(selection.value, 'b');
        expect(selection.log, <String>['b']);
        expect(focusedLabel(tester), 'B');
      });

      testWidgets('Left selects the previous one', (tester) async {
        final selection = Selection('c');
        await tester.pumpWidget(wrap(keyboardHost(selection)));
        await tabThrough(tester, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();

        expect(selection.value, 'b');
        expect(focusedLabel(tester), 'B');
      });

      testWidgets('Right from the last tab wraps to the first', (tester) async {
        final selection = Selection('d');
        await tester.pumpWidget(wrap(keyboardHost(selection)));
        await tabThrough(tester, 2);
        expect(focusedLabel(tester), 'D');

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();

        expect(selection.value, 'a');
        expect(focusedLabel(tester), 'A');
      });

      testWidgets('Left from the first wraps to the last', (tester) async {
        final selection = Selection('a');
        await tester.pumpWidget(wrap(keyboardHost(selection)));
        await tabThrough(tester, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();

        expect(selection.value, 'd');
        expect(focusedLabel(tester), 'D');
      });

      testWidgets('Home and End go to the ends', (tester) async {
        final selection = Selection('b');
        await tester.pumpWidget(wrap(keyboardHost(selection)));
        await tabThrough(tester, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        expect(selection.value, 'd');
        expect(focusedLabel(tester), 'D');

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pumpAndSettle();
        expect(selection.value, 'a');
        expect(focusedLabel(tester), 'A');
      });

      testWidgets('Enter still activates the focused tab', (tester) async {
        // The arrows select, but a focused control answering Enter is the other
        // half of what a keyboard user expects, and SlateFocusable already
        // provides it. Worth pinning: the arrow handler must not have eaten it.
        final selection = Selection('c');
        await tester.pumpWidget(wrap(keyboardHost(selection)));
        await tabThrough(tester, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(selection.log, <String>['c']);
      });

      testWidgets('the arrows do nothing from outside the strip', (
        tester,
      ) async {
        // Handled on a node above the tabs, not globally. With focus on the
        // button above the ribbon, Right is the traversal key it always was.
        final selection = Selection('b');
        await tester.pumpWidget(wrap(keyboardHost(selection)));
        await tabThrough(tester, 1);
        expect(focusedLabel(tester), 'Before');

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();

        expect(selection.value, 'b');
        expect(selection.log, isEmpty);
      });

      testWidgets('a one-tab strip survives its own arrow keys', (
        tester,
      ) async {
        final selection = Selection('a');
        await tester.pumpWidget(
          wrap(keyboardHost(selection, ids: const <String>['a'])),
        );
        await tabThrough(tester, 2);
        expect(focusedLabel(tester), 'A');

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(focusedLabel(tester), 'A');
        expect(selection.log, isEmpty, reason: 'reselected the only tab');
      });
    });

    group('what a screen reader hears', () {
      testWidgets('a tab strip, not a row of unrelated buttons', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(wrap(ribbon()));

        expect(
          find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.role == SemanticsRole.tabBar,
          ),
          findsOneWidget,
        );
        handle.dispose();
      });

      testWidgets('each tab is a tab, in a group only one can be chosen from', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(wrap(ribbon()));

        for (final label in <String>['Home', 'Insert']) {
          final properties = tabPropertiesFor(tester, label);
          expect(properties.role, SemanticsRole.tab, reason: label);
          expect(properties.inMutuallyExclusiveGroup, isTrue, reason: label);
          // Announced as buttons, N tabs are N controls that happen to sit in
          // a row, with nothing saying that choosing one unchooses the rest.
          expect(properties.button, isNot(isTrue), reason: label);
        }
        handle.dispose();
      });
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

      testWidgets('and takes it away again when nothing is out of sight', (
        tester,
      ) async {
        final Finder thumb = find.descendant(
          of: find.byType(SlateScrollbar),
          matching: find.byType(DecoratedBox),
        );
        Widget at(double width) => wrap(
          SizedBox(
            width: width,
            child: SlateRibbon(
              selectedId: 'home',
              onSelected: (_) {},
              tabs: <SlateRibbonTab>[
                SlateRibbonTab(
                  id: 'home',
                  label: 'Home',
                  body: (_) => const SizedBox(width: 400),
                ),
              ],
            ),
          ),
        );
        await tester.pumpWidget(at(200));
        await tester.pumpAndSettle();
        expect(thumb, findsOneWidget);
        await tester.pumpWidget(at(600));
        await tester.pumpAndSettle();
        expect(thumb, findsNothing);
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

  group('collapsed', () {
    testWidgets('puts the band away and keeps the strip', (tester) async {
      await tester.pumpWidget(wrap(ribbon()));
      final expanded = tester.getSize(find.byType(SlateRibbon));
      expect(find.text('Bold'), findsOneWidget);

      await tester.pumpWidget(wrap(ribbon(collapsed: true)));
      await tester.pumpAndSettle();

      // Not built at all, rather than built at no height: the point of putting
      // a command surface away is giving the height back to what is under it.
      expect(find.text('Bold'), findsNothing);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Insert'), findsOneWidget);

      const metrics = SlateMetrics();
      expect(
        tester.getSize(find.byType(SlateRibbon)).height,
        expanded.height - metrics.ribbonHeight,
      );
      expect(
        tester.getSize(find.byType(SlateRibbon)).height,
        metrics.tabHeight,
      );
    });

    testWidgets('the tabs still report a click', (tester) async {
      final chosen = <String>[];
      await tester.pumpWidget(
        wrap(ribbon(collapsed: true, onSelected: chosen.add)),
      );

      await tester.tap(find.text('Insert'));
      await tester.pumpAndSettle();

      // What the click *means* while collapsed is the caller's: the strip
      // reports it, and a caller wanting Word's behaviour expands in response.
      expect(chosen, <String>['insert']);
    });

    testWidgets('the strip carries the hairline the band would have', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(ribbon(collapsed: true)));

      // Without it the chrome runs into whatever is under the ribbon.
      final strip = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(SlateRibbon),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(strip.foregroundDecoration, isA<BoxDecoration>());
      expect((strip.foregroundDecoration! as BoxDecoration).border, isNotNull);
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

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

/// Puts [child] under a Material app themed by [theme], which is how the kit is
/// meant to be installed and therefore how it should be tested.
Widget wrap(
  Widget child, {
  SlateThemeData theme = const SlateThemeData.dark(),
}) {
  return MaterialApp(
    theme: theme.toMaterialTheme(),
    home: SlateTheme(
      data: theme,
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

/// Moves a mouse pointer onto [finder] and leaves it there.
///
/// Half of this kit's design lives in the hover state, so a test that cannot
/// hover cannot check the thing that was actually designed.
Future<void> hover(WidgetTester tester, Finder finder) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await tester.pump();
  await gesture.moveTo(tester.getCenter(finder));
  await tester.pumpAndSettle();
}

/// How many tab stops the widget found by [finder] contributes.
///
/// Counted off the real focus manager rather than by looking for `Focus`
/// widgets: `traversalDescendants` is exactly the set `Tab` walks, so a node
/// that exists but is skipped or disabled is not counted — which is the
/// difference the roving tab strip and every disabled control depend on.
int focusStopsIn(WidgetTester tester, Finder finder) {
  final Element root = tester.element(finder);
  var stops = 0;
  for (final node
      in tester.binding.focusManager.rootScope.traversalDescendants) {
    final BuildContext? context = node.context;
    if (context == null) continue;
    var inside = identical(context, root);
    context.visitAncestorElements((Element ancestor) {
      if (identical(ancestor, root)) {
        inside = true;
        return false;
      }
      return true;
    });
    if (inside) stops++;
  }
  return stops;
}

/// The decoration of the outermost [Container] a widget draws itself with.
BoxDecoration decorationOf(WidgetTester tester, Finder widget) {
  final container = tester.widget<Container>(
    find.descendant(of: widget, matching: find.byType(Container)).first,
  );
  return container.decoration! as BoxDecoration;
}

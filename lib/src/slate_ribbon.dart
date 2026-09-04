import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/material.dart';

import 'slate_controls.dart';
import 'slate_focus.dart';
import 'slate_scrollbar.dart';
import 'slate_theme.dart';

/// A cluster of related commands, captioned underneath.
///
/// The unit a ribbon is built out of: a handful of controls that belong
/// together, a name for the set, and a hairline to the next one. The caption
/// goes *below* the controls rather than above them, which is what keeps the
/// commands on the same reading line across the whole band — a caption on top
/// would push every group's first row down by the height of a word.
///
/// The group draws the hairline on its own trailing edge rather than the band
/// interleaving separators between children. A band that inserts the rules has
/// to know how many groups there are, which makes a group composed anywhere
/// else — in a popover, in a collapsed overflow menu — arrive without one.
class SlateRibbonGroup extends StatelessWidget {
  const SlateRibbonGroup({
    required this.caption,
    required this.children,
    this.trailingRule = true,
    super.key,
  });

  /// The set's name. A parameter, like every string in this kit.
  final String caption;

  /// The commands, laid out in a row. Usually [SlateRibbonButton]s, but a
  /// group is free to hold a select, a field or a column of small controls —
  /// which is most of what makes a ribbon denser than a toolbar.
  final List<Widget> children;

  /// Whether to draw the hairline after this group.
  ///
  /// The rule belongs to the group rather than to the band, so a group reads as
  /// one wherever it is put -- but the last group in a band has nothing to be
  /// separated from, and a rule there terminates the band against empty space
  /// instead of dividing it. Pass false for the last group.
  final bool trailingRule;

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final metrics = theme.metrics;

    // The band, minus the padding above and below, minus the caption: an
    // explicit number rather than an Expanded, so a group is the same height
    // wherever it is put — including a test or a gallery row, where there is
    // no band around it to be expanded inside of.
    final content =
        metrics.ribbonHeight - metrics.gap - metrics.ribbonCaptionHeight;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: metrics.ribbonGroupGap,
            vertical: metrics.gap / 2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                height: content,
                child: Row(mainAxisSize: MainAxisSize.min, children: children),
              ),
              SizedBox(
                height: metrics.ribbonCaptionHeight,
                child: Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.sectionStyle,
                ),
              ),
            ],
          ),
        ),
        // The hairline carries its own height. A vertical separator is a
        // Container with a width and no height, and a Container with neither a
        // height nor a bounded one to fill sizes itself to nothing — so in a
        // centred row the rule is there, laid out, and zero pixels tall.
        if (trailingRule)
          SizedBox(
            height: metrics.ribbonHeight,
            child: SlateSeparator(vertical: true, inset: metrics.gap / 2),
          ),
      ],
    );
  }
}

/// One tab of a [SlateRibbon], and the commands it reveals.
@immutable
class SlateRibbonTab {
  const SlateRibbonTab({
    required this.id,
    required this.label,
    required this.body,
    this.tooltip,
  });

  /// Identifies the tab to the caller. The ribbon never interprets it.
  final String id;

  final String label;

  /// The commands this tab shows, usually a row of [SlateRibbonGroup]s.
  ///
  /// A builder rather than a widget, so only the selected tab's commands are
  /// ever constructed. A ribbon rebuilds whenever the thing it reflects
  /// changes -- which for a text editor is every keystroke that moves the
  /// caret between formats -- and a band of eight tabs would otherwise build
  /// eight dense rows to show one.
  ///
  /// Laid out inside a horizontal scroll view, so it must size itself on the
  /// main axis: a row here needs `mainAxisSize: MainAxisSize.min` and cannot
  /// hold a `Spacer`. That is the contract the document tab strip already
  /// lives with, and it is what lets a band narrower than its commands scroll
  /// rather than drop the last group off the edge.
  final WidgetBuilder body;

  /// The longer explanation. The label is already on the surface, so this is
  /// optional — unlike on a control whose only name is a glyph.
  final String? tooltip;
}

/// The command band across the top of the window: a strip of tabs, and the
/// selected tab's commands beneath it.
///
/// A band sits *inside* the window, so it is drawn flat — the chrome and panel
/// roles with a hairline under them, and no shadow. The shadow vocabulary
/// belongs to the things that float over a window: menus, popovers, dialogs.
///
/// Which tab is selected stays the caller's. The ribbon reports the id that was
/// clicked and draws whichever one it is told to.
class SlateRibbon extends StatefulWidget {
  const SlateRibbon({
    required this.tabs,
    required this.selectedId,
    required this.onSelected,
    this.trailing = const <Widget>[],
    super.key,
  });

  final List<SlateRibbonTab> tabs;

  /// An id no tab carries shows an empty body rather than throwing, which is
  /// what a band rebuilt against a changed tab list needs.
  final String? selectedId;

  final ValueChanged<String> onSelected;

  /// Controls pinned to the trailing edge of the tab strip — collapsing the
  /// band, help, an account.
  final List<Widget> trailing;

  @override
  State<SlateRibbon> createState() => _SlateRibbonState();
}

class _SlateRibbonState extends State<SlateRibbon> {
  final ScrollController _strip = ScrollController();
  final ScrollController _band = ScrollController();

  @override
  void didUpdateWidget(SlateRibbon oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A tab opens at its first group. Carrying the offset across means the
    // commands somebody last scrolled to on one tab decide where a different
    // tab opens, which reads as a band that has lost its first group.
    //
    // After the frame, not during it: the swap arrives mid-build, and jumping
    // a position notifies its listeners — one of which is the scrollbar in the
    // subtree currently being rebuilt.
    if (oldWidget.selectedId != widget.selectedId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _band.hasClients) _band.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _strip.dispose();
    _band.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final palette = theme.palette;
    final metrics = theme.metrics;

    WidgetBuilder? body;
    for (final tab in widget.tabs) {
      if (tab.id == widget.selectedId) body = tab.body;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // A group of its own: the tabs are one thing to the keyboard, not a
        // stop each interleaved with whatever the geometry puts beside them.
        FocusTraversalGroup(
          child: Container(
            height: metrics.tabHeight,
            color: palette.chrome,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _Sideways(
                    controller: _strip,
                    child: Row(
                      // A row in a horizontal scroll view has an unbounded
                      // main axis: it must size to its children.
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        for (final tab in widget.tabs)
                          _RibbonTab(
                            tab: tab,
                            selected: tab.id == widget.selectedId,
                            onSelected: () => widget.onSelected(tab.id),
                          ),
                      ],
                    ),
                  ),
                ),
                ...widget.trailing,
              ],
            ),
          ),
        ),
        Container(
          height: metrics.ribbonHeight,
          decoration: BoxDecoration(color: palette.panel),
          // The hairline is painted over the band rather than bordering it. A
          // border on the decoration insets the child by its width, which
          // leaves the body a pixel shorter than the height a group is built
          // to — so every group overflows the band it was measured for.
          foregroundDecoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.separator)),
          ),
          // The scrollbar is laid *over* the band rather than under it. The
          // band is a fixed height every group is measured against, and a bar
          // taking eleven of those pixels off the bottom would shorten every
          // group by them whether or not there was anything to scroll.
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: _Sideways(
                  controller: _band,
                  child: body?.call(context) ?? const SizedBox.shrink(),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SlateScrollbar.forController(
                  axis: Axis.horizontal,
                  controller: _band,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A horizontal run of chrome a mouse can actually scroll.
///
/// Two defaults have to be undone for that, and neither announces itself.
///
/// **A mouse cannot drag a scrollable on desktop.** A `ScrollBehavior` leaves
/// [PointerDeviceKind.mouse] out of its drag devices there, on the reasoning
/// that a desktop user has a wheel and a scrollbar instead. Click and drag on a
/// band therefore does nothing at all.
///
/// **A vertical wheel does not drive a horizontal scrollable.** It reads the
/// horizontal component of the scroll delta and ignores the vertical one, so
/// the wheel a person actually has moves nothing either.
///
/// Between the two, a group past the edge of a narrow window is unreachable
/// with a mouse — and for a command surface, a command that cannot be reached
/// is a command that does not exist.
class _Sideways extends StatelessWidget {
  const _Sideways({required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  void _onSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !controller.hasClients) return;
    // A wheel that is already horizontal is the scrollable's own business:
    // handling it here as well would move the band twice per notch.
    if (event.scrollDelta.dx != 0) return;

    final position = controller.position;
    final target = (position.pixels + event.scrollDelta.dy).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target != position.pixels) position.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);

    return Listener(
      onPointerSignal: _onSignal,
      child: ScrollConfiguration(
        behavior: behavior.copyWith(
          dragDevices: <PointerDeviceKind>{
            ...behavior.dragDevices,
            PointerDeviceKind.mouse,
          },
          // The kit draws its own, where one belongs.
          scrollbars: false,
        ),
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: Axis.horizontal,
          child: child,
        ),
      ),
    );
  }
}

/// One tab in the strip.
///
/// A sibling of the document tab rather than a variant of it. A document tab
/// closes, goes modified, and turns italic while it is a preview; a command tab
/// does none of those, and it counts no double click — the pair timer that
/// exists there to pin a preview would cost this one a delay for nothing.
class _RibbonTab extends StatefulWidget {
  const _RibbonTab({
    required this.tab,
    required this.selected,
    required this.onSelected,
  });

  final SlateRibbonTab tab;
  final bool selected;
  final VoidCallback onSelected;

  @override
  State<_RibbonTab> createState() => _RibbonTabState();
}

class _RibbonTabState extends State<_RibbonTab> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final palette = theme.palette;
    final metrics = theme.metrics;

    Widget tab = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: SlateFocusable(
        onPressed: widget.onSelected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSelected,
          child: Semantics(
            label: widget.tab.tooltip ?? widget.tab.label,
            button: true,
            selected: widget.selected,
            child: Container(
              height: metrics.tabHeight,
              padding: EdgeInsets.symmetric(horizontal: metrics.pad),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // The selected tab takes the colour of the panel below it, so
                // the two read as one surface opening off the strip rather
                // than as a highlighted button sitting on top of it.
                color: widget.selected
                    ? palette.panel
                    : _hover
                    ? palette.hover
                    : const Color(0x00000000),
                border: Border(
                  top: BorderSide(
                    color: widget.selected
                        ? palette.accent
                        : const Color(0x00000000),
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                widget.tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.copyWith(
                  color: widget.selected ? palette.ink : palette.inkDim,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tab.tooltip case final message?) {
      tab = Tooltip(message: message, child: tab);
    }
    return tab;
  }
}

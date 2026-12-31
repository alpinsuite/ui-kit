import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart'
    show KeyDownEvent, KeyEvent, KeyRepeatEvent, LogicalKeyboardKey;

import 'slate_controls.dart';
import 'slate_focus.dart';
import 'slate_icons.dart';
import 'slate_scrollbar.dart';
import 'slate_theme.dart';

/// The corner control that opens a group's full dialog.
///
/// Word puts one at the bottom-right of Font, Paragraph and several other
/// groups: the band shows the commands worth a click, and the launcher is the
/// way to everything else. Present or absent is the object; enabled or disabled
/// is [onPressed], as everywhere in this kit.
///
/// The glyph is not a parameter. A launcher is a convention rather than a
/// command, and a group whose corner mark differs from its neighbours' reads as
/// something else entirely.
@immutable
class SlateRibbonLauncher {
  const SlateRibbonLauncher({required this.tooltip, required this.onPressed});

  /// Required, not optional. The control is a glyph with no name on the
  /// surface, so without this it is unusable with a screen reader and a guess
  /// with one.
  final String tooltip;

  /// Null disables it. A dialog that cannot be opened yet is a real state, and
  /// hiding the launcher instead moves the caption of a group between two
  /// openings of the same document.
  final VoidCallback? onPressed;
}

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
    this.launcher,
    this.trailingRule = true,
    super.key,
  });

  /// The set's name. A parameter, like every string in this kit.
  final String caption;

  /// The commands, laid out in a row. Usually [SlateRibbonButton]s, but a
  /// group is free to hold a select, a field or a column of small controls —
  /// which is most of what makes a ribbon denser than a toolbar.
  final List<Widget> children;

  /// The corner control that opens this group's full dialog, if it has one.
  ///
  /// Drawn at the trailing end of the caption row, which is the only space a
  /// group has spare. It costs the group no height and moves the caption not at
  /// all -- see the caption row in [build].
  final SlateRibbonLauncher? launcher;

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
        // **The launcher is laid over the group, not into it.** A row of
        // [caption, launcher] shifts every captioned group left by half a
        // launcher, and a band of groups then stops reading along one line;
        // padding the caption to make room instead makes a short-captioned
        // group wider the moment it gains a launcher. Positioned in a Stack it
        // contributes nothing to the group's size and moves the caption not at
        // all -- which the tests assert against a group built both ways.
        //
        // The caption is then held clear of it by a symmetric inset -- see
        // the caption row below.
        Stack(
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: children,
                    ),
                  ),
                  SizedBox(
                    height: metrics.ribbonCaptionHeight,
                    // Inset on **both** sides by exactly the launcher's width,
                    // so the caption stops where the launcher starts and its
                    // centre stays the group's centre. Insetting only the
                    // trailing side would clear the launcher and push every
                    // caption off centre, which is the thing the Stack above
                    // exists to avoid.
                    //
                    // A group whose caption is wider than its commands does get
                    // wider when it gains a launcher, and should: it now has to
                    // hold both. A group whose commands are the wider -- which
                    // is nearly all of them -- does not change size at all.
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: launcher == null
                            ? 0
                            : metrics.ribbonLauncherSize,
                      ),
                      child: Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.sectionStyle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (launcher case final launcher?)
              Positioned(
                // Inset by the group's own padding, so the launcher lands at
                // the trailing end of the caption row rather than against the
                // hairline. It is exactly as tall as that row.
                right: metrics.ribbonGroupGap,
                bottom: metrics.gap / 2,
                child: _Launcher(launcher: launcher),
              ),
          ],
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

/// The launcher itself: a hit target the height of the caption row.
///
/// **It is as big as the row it lives in and no bigger.** Sixteen points square
/// is under WCAG 2.2's 24x24 pointer target (2.5.8, level AA), and there is no
/// way to meet that here without growing [SlateMetrics.ribbonCaptionHeight] and
/// with it the whole band — which moves every group in every ribbon, captioned
/// or not, for a control most groups do not have. Filling the row is the most
/// target there is to give. A caller who needs the criterion met puts the same
/// command in the group as a [SlateRibbonButton], where there is room for it.
class _Launcher extends StatefulWidget {
  const _Launcher({required this.launcher});

  final SlateRibbonLauncher launcher;

  @override
  State<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<_Launcher> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final palette = theme.palette;
    final metrics = theme.metrics;
    final onPressed = widget.launcher.onPressed;
    final enabled = onPressed != null;

    return Tooltip(
      message: widget.launcher.tooltip,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: SlateFocusable(
          onPressed: onPressed,
          borderRadius: BorderRadius.circular(metrics.radius),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: Semantics(
              label: widget.launcher.tooltip,
              button: true,
              enabled: enabled,
              child: Container(
                width: metrics.ribbonLauncherSize,
                height: metrics.ribbonLauncherSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _hover && enabled
                      ? palette.hover
                      : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(metrics.radius),
                ),
                child: SlateIcon(
                  SlateIcons.dialogLauncher,
                  // Inset from the box by half a gap, which is the room a
                  // hover shape needs to read as a shape rather than as a
                  // rectangle drawn round the glyph.
                  size: metrics.ribbonLauncherSize - metrics.gap / 2,
                  color: !enabled
                      ? palette.inkDim.withValues(alpha: 0.4)
                      : _hover
                      ? palette.ink
                      : palette.inkDim,
                ),
              ),
            ),
          ),
        ),
      ),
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
///
/// **The strip is one tab stop, and the arrows move within it** — a roving
/// tabindex, which is what a desktop tab strip and the ARIA tabs pattern both
/// do. `Tab` enters the strip at the *selected* tab, Left and Right move and
/// select, Home and End go to the ends, and `Tab` again leaves the strip
/// altogether rather than walking along it.
///
/// The commands in the band below are still a stop each. Getting past those is
/// a separate question with a real decision in it — Word answers it with Alt
/// access keys rather than with traversal — and it is deliberately not guessed
/// at here.
class SlateRibbon extends StatefulWidget {
  const SlateRibbon({
    required this.tabs,
    required this.selectedId,
    required this.onSelected,
    this.trailing = const <Widget>[],
    this.collapsed = false,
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

  /// Whether the band is put away, leaving the tab strip.
  ///
  /// **The band is not built at all**, rather than built at no height or built
  /// and hidden: the point of collapsing a command surface is to give the
  /// height back to whatever is under it, and a box of zero height still costs
  /// the layout of everything inside it on every rebuild. The selected tab's
  /// [SlateRibbonTab.body] is not called while this is true.
  ///
  /// The tabs stay, and stay clickable. What a click on one *means* while
  /// collapsed is the caller's: [onSelected] is reported as it always is, and a
  /// caller that wants Word's behaviour expands in response to it.
  final bool collapsed;

  @override
  State<SlateRibbon> createState() => _SlateRibbonState();
}

class _SlateRibbonState extends State<SlateRibbon> {
  final ScrollController _strip = ScrollController();
  final ScrollController _band = ScrollController();

  /// One focus node per tab, owned here rather than by the tab.
  ///
  /// Moving between tabs is the strip's business, and it has to be able to hand
  /// focus to a tab other than the one currently building — which it cannot do
  /// if each tab keeps its node to itself.
  final List<FocusNode> _tabNodes = <FocusNode>[];

  @override
  void initState() {
    super.initState();
    _syncNodes();
  }

  @override
  void didUpdateWidget(SlateRibbon oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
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
    for (final node in _tabNodes) {
      node.dispose();
    }
    _strip.dispose();
    _band.dispose();
    super.dispose();
  }

  /// Index of the selected tab, or -1 when the id names none of them.
  int get _selectedIndex {
    for (var i = 0; i < widget.tabs.length; i++) {
      if (widget.tabs[i].id == widget.selectedId) return i;
    }
    return -1;
  }

  /// Where an arrow key counts from: the tab that actually has focus, falling
  /// back to the selected one.
  ///
  /// The two are normally the same, because the arrows select as they move. They
  /// come apart when a caller declines a selection it was reported — and
  /// counting from the selection there would leave the arrows pinned to one
  /// tab, walking to the same neighbour and back for ever.
  int get _focusedIndex {
    for (var i = 0; i < _tabNodes.length; i++) {
      if (_tabNodes[i].hasFocus) return i;
    }
    final selected = _selectedIndex;
    return selected < 0 ? 0 : selected;
  }

  /// Keeps one node per tab, and keeps exactly one of them reachable by `Tab`.
  ///
  /// A roving tabindex, which is what a desktop tab strip and the ARIA tabs
  /// pattern both do: the strip is **one** stop, `Tab` enters it at the selected
  /// tab, the arrows move within it, and `Tab` again leaves it altogether. The
  /// alternative — every tab its own stop — puts the whole command surface
  /// between the window furniture and the document, so somebody heading for
  /// their text with the keyboard walks the entire ribbon to get there.
  ///
  /// Nodes are never removed, only added. A shorter tab list leaves a spare node
  /// unattached, which costs nothing; disposing it here would free a node whose
  /// [Focus] is still mounted for the rest of this frame.
  void _syncNodes() {
    while (_tabNodes.length < widget.tabs.length) {
      _tabNodes.add(
        FocusNode(debugLabel: 'SlateRibbon tab ${_tabNodes.length}'),
      );
    }
    // With nothing selected the first tab holds the stop, or the strip would be
    // unreachable from the keyboard entirely.
    final selected = _selectedIndex;
    final stop = selected < 0 ? 0 : selected;
    for (var i = 0; i < _tabNodes.length; i++) {
      _tabNodes[i].skipTraversal = i != stop;
    }
  }

  /// Arrows, Home and End, handled above the tabs so one node sees them all.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (widget.tabs.isEmpty) return KeyEventResult.ignored;

    final from = _focusedIndex;
    final last = widget.tabs.length - 1;
    final int to;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
        // Wrapping, as Word's ribbon and the ARIA pattern both do. A strip is a
        // short ring the user can see all of, not a list with an end to fall
        // off.
        to = from == last ? 0 : from + 1;
      case LogicalKeyboardKey.arrowLeft:
        to = from == 0 ? last : from - 1;
      case LogicalKeyboardKey.home:
        to = 0;
      case LogicalKeyboardKey.end:
        to = last;
      default:
        return KeyEventResult.ignored;
    }

    _tabNodes[to].requestFocus();
    // The arrow *selects*, rather than moving focus and waiting for Enter.
    // Word does, and the reason it can is that a ribbon tab costs nothing to
    // visit: it swaps the band and changes no document. Where arrowing onto a
    // thing would commit to it — a list of files about to be deleted — the
    // other half of the convention is the right one.
    if (widget.tabs[to].id != widget.selectedId) {
      widget.onSelected(widget.tabs[to].id);
    }
    return KeyEventResult.handled;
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
        // A group of its own: the strip and whatever is pinned beside it are one
        // run to the keyboard, not stops interleaved with whatever the geometry
        // puts nearby.
        FocusTraversalGroup(
          // Above the tabs rather than on each of them, so one handler sees the
          // arrows whichever tab holds focus. It takes no focus itself; a
          // [Focus] is in the ancestor chain of the nodes below it either way,
          // which is all a key handler needs.
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _onKey,
            child: Container(
              height: metrics.tabHeight,
              decoration: BoxDecoration(color: palette.chrome),
              // Collapsed, the strip is the whole of the band and needs the
              // hairline the band would have carried — without it the chrome
              // runs into the document. Painted over rather than bordered, for
              // the reason the band's own says.
              foregroundDecoration: widget.collapsed
                  ? BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: palette.separator),
                      ),
                    )
                  : null,
              child: Row(
                children: <Widget>[
                  Expanded(
                    // One node for the whole strip, and the children announced
                    // separately inside it, so a screen reader hears a tab strip
                    // with a selected tab in it rather than a row of unrelated
                    // buttons.
                    child: _Sideways(
                      controller: _strip,
                      child: Semantics(
                        // Inside the scroll view, wrapping the tabs and nothing
                        // else. A tab bar node is checked for having none but
                        // tab-role children, and outside the scroll view its
                        // one child is the scrollable.
                        role: widget.tabs.isEmpty
                            ? SemanticsRole.none
                            : SemanticsRole.tabBar,
                        container: true,
                        explicitChildNodes: true,
                        child: Row(
                          // A row in a horizontal scroll view has an unbounded
                          // main axis: it must size to its children.
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            for (final (index, tab) in widget.tabs.indexed)
                              _RibbonTab(
                                tab: tab,
                                selected: tab.id == widget.selectedId,
                                focusNode: _tabNodes[index],
                                onSelected: () => widget.onSelected(tab.id),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ...widget.trailing,
                ],
              ),
            ),
          ),
        ),
        if (!widget.collapsed)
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
            //
            // Thinner than the others for the same reason: at their width it
            // lay across the captions, and a caption is what says which group
            // is half out of sight. The wheel scrolls the band from anywhere
            // on it, so nobody depends on catching this.
            //
            // And told when the band's extent changes. A controller speaks up
            // when its offset moves and not for this, so the bar went on
            // promising more band on a tab that fits its window.
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                setState(() {});
                return false;
              },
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
                      thickness: 7,
                    ),
                  ),
                ],
              ),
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
    required this.focusNode,
    required this.onSelected,
  });

  final SlateRibbonTab tab;
  final bool selected;

  /// Supplied by the strip, which sets `skipTraversal` on it: only the selected
  /// tab is a stop, and the arrows move which node that is.
  final FocusNode focusNode;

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
        focusNode: widget.focusNode,
        onPressed: widget.onSelected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSelected,
          child: Semantics(
            // A tab, not a button. Announced as buttons these are N unrelated
            // controls that happen to sit in a row, with nothing saying that
            // choosing one unchooses the rest; `inMutuallyExclusiveGroup` says
            // it on the platforms that have no tab role to map onto.
            //
            // What is still missing is Flutter's own "Tab 2 of 4" — that is a
            // localised string, and this kit ships no localisations. A caller
            // that wants it puts it in [SlateRibbonTab.tooltip], which is what
            // a screen reader reads here when it is set.
            role: SemanticsRole.tab,
            inMutuallyExclusiveGroup: true,
            label: widget.tab.tooltip ?? widget.tab.label,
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

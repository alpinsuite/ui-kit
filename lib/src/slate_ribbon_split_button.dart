import 'package:flutter/material.dart';

import 'slate_focus.dart';
import 'slate_icons.dart';
import 'slate_menu.dart';
import 'slate_theme.dart';

/// A ribbon command whose lower half opens a list of alternatives.
///
/// Word's Paste: one large cell, the glyph on top pastes, the name and chevron
/// underneath open Paste, Paste Special and Keep Text Only. **Two targets in
/// one cell**, and that is the whole point — the common case costs one click
/// and never shows the list, and the alternatives are one click away rather
/// than a button away.
///
/// **A sibling of [SlateRibbonButton], not a mode on it.** A plain cell is one
/// hit region, one hover state and one focus stop; this is two of each, plus a
/// [MenuAnchor], a [MenuController] and a focus node with a lifetime. Folded
/// into one widget, half the fields of the plain button become conditionally
/// meaningful and every cell in the band carries a menu anchor it never opens.
/// The kit drew this line once already, between `SlateIconButton` and
/// `SlateSplitButton`.
///
/// **The split runs across the cell, not down it.** `SlateSplitButton` puts its
/// halves side by side because it is a wide, short control. A ribbon cell is a
/// glyph over a name, so a vertical seam would cut both of them in half; the
/// horizontal one falls exactly where the cell is already divided.
///
/// **Only the half under the pointer lights**, which is `SlateSplitButton`'s
/// rule and exists for the same reason: lighting both together makes the cell
/// look like one button, and the reader then finds the second target by
/// accident.
///
/// The kit knows nothing about what is in the list. [menuChildren] is whatever
/// the caller puts there, the same contract [MenuAnchor] has.
class SlateRibbonSplitButton extends StatefulWidget {
  const SlateRibbonSplitButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.menuChildren,
    this.tooltip,
    this.menuTooltip,
    this.selected = false,
    super.key,
  });

  final SlateIconDraw icon;

  /// Drawn under the glyph, beside the chevron. A parameter, like every string
  /// in this kit.
  ///
  /// One line here, unlike [SlateRibbonButton]'s two: the label shares its row
  /// with the chevron, and a second line would push the pair out of the menu
  /// half.
  final String label;

  /// The default action. Null disables *that half only* — a paste command with
  /// an empty clipboard still has alternatives worth reading.
  final VoidCallback? onPressed;

  /// The rows behind the chevron.
  ///
  /// An empty list draws no chevron and makes the whole cell one action target,
  /// which is what the control is when it has nothing to offer. A chevron with
  /// nothing behind it is a claim about what is there, and disabling it does
  /// not help: in `inkDim` it looks live, and in `border` it reads as a
  /// rendering fault. A command that will never have alternatives wants
  /// [SlateRibbonButton] instead.
  final List<Widget> menuChildren;

  /// The longer explanation for the action half. Optional, because the label is
  /// already on the surface; when it is absent the label is what a screen
  /// reader announces.
  final String? tooltip;

  /// The menu half's own, falling back to [tooltip]. A tooltip that says
  /// nothing is worse than one that repeats.
  final String? menuTooltip;

  /// Whether the default action is currently in effect.
  final bool selected;

  @override
  State<SlateRibbonSplitButton> createState() => _SlateRibbonSplitButtonState();
}

class _SlateRibbonSplitButtonState extends State<SlateRibbonSplitButton> {
  final MenuController _controller = MenuController();

  /// The menu half's focus node, handed to the anchor as well.
  ///
  /// A [MenuAnchor] closes when focus lands outside it, and a focusable trigger
  /// puts a focus node exactly there — so opening the list from the keyboard
  /// would shut it again on the way in. `childFocusNode` is what tells the
  /// anchor this node belongs to the menu.
  final FocusNode _menu = FocusNode(debugLabel: 'SlateRibbonSplitButton');

  bool _onAction = false;
  bool _onMenu = false;

  /// Matches [SlateRibbonButton]'s. The weight is in grid units and the painter
  /// scales the stroke with the glyph, so a ribbon-sized glyph needs a lighter
  /// one to read at the same weight as the bar above it.
  static const double _iconWeight = 1.2;

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final palette = theme.palette;
    final metrics = theme.metrics;
    final hasMenu = widget.menuChildren.isNotEmpty;
    final actionEnabled = widget.onPressed != null;
    final menuLit = _onMenu || _controller.isOpen;

    Color ink({required bool enabled, required bool lit}) => !enabled
        ? palette.inkDim.withValues(alpha: 0.4)
        : lit
        ? palette.ink
        : palette.inkDim;

    Widget half({
      required Widget child,
      required double height,
      required bool lit,
      required bool enabled,
      required VoidCallback? onPressed,
      required BorderRadius corners,
      required String? tooltip,
      required String semanticLabel,
      required ValueChanged<bool> onHover,
      FocusNode? focusNode,
      bool selected = false,
    }) {
      Widget region = MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => onHover(true),
        onExit: (_) => onHover(false),
        child: SlateFocusable(
          focusNode: focusNode,
          onPressed: enabled ? onPressed : null,
          borderRadius: corners,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? onPressed : null,
            child: Semantics(
              label: semanticLabel,
              button: true,
              selected: selected,
              enabled: enabled,
              child: Container(
                height: height,
                padding: EdgeInsets.symmetric(horizontal: metrics.gap / 2),
                decoration: BoxDecoration(
                  // A disabled half never lights, however long the pointer
                  // rests on it: a shape that arrives under the cursor is a
                  // promise the control will do something.
                  color: !enabled
                      ? const Color(0x00000000)
                      : selected
                      ? palette.selected
                      : lit
                      ? palette.hover
                      : const Color(0x00000000),
                  borderRadius: corners,
                ),
                // Centred by a Center rather than by an `alignment` on the
                // Container: a box with an alignment takes the largest size its
                // constraints allow, which with a maximum width set makes every
                // command in the band exactly that wide.
                child: Center(child: child),
              ),
            ),
          ),
        ),
      );
      if (tooltip != null) {
        region = Tooltip(message: tooltip, child: region);
      }
      return region;
    }

    Widget labelText({required bool lit, required bool enabled}) => Text(
      widget.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: theme.textStyle.copyWith(
        color: ink(enabled: enabled, lit: lit),
        fontSize: metrics.smallFontSize,
        height: 1.1,
      ),
    );

    final glyph = SlateIcon(
      widget.icon,
      size: metrics.ribbonIconSize,
      color: widget.selected && actionEnabled
          ? palette.accent
          : ink(enabled: actionEnabled, lit: _onAction || widget.selected),
      weight: _iconWeight,
    );

    // With no list the cell is a plain command and its one region is the whole
    // of it, glyph and label together. A dead lower half would be worse than
    // either shape.
    final action = half(
      height: hasMenu
          ? metrics.ribbonSplitActionHeight
          : metrics.ribbonButtonHeight,
      lit: _onAction || widget.selected,
      enabled: actionEnabled,
      selected: widget.selected,
      onPressed: widget.onPressed,
      corners: hasMenu
          ? BorderRadius.vertical(top: Radius.circular(metrics.radius))
          : BorderRadius.circular(metrics.radius),
      tooltip: widget.tooltip,
      semanticLabel: widget.tooltip ?? widget.label,
      onHover: (over) => setState(() => _onAction = over),
      child: hasMenu
          ? glyph
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                glyph,
                SizedBox(height: metrics.gap / 2),
                labelText(
                  lit: _onAction || widget.selected,
                  enabled: actionEnabled,
                ),
              ],
            ),
    );

    Widget cell(Widget child) => Container(
      height: metrics.ribbonButtonHeight,
      constraints: BoxConstraints(
        minWidth: metrics.ribbonButtonMinWidth,
        maxWidth: metrics.ribbonButtonMaxWidth,
      ),
      // The cell is as wide as its widest half, and both halves are that wide,
      // or the seam between them is a step. A stretched Column takes the whole
      // of a bounded width instead — which here is the maximum — so the width
      // has to be measured rather than assumed.
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[child],
        ),
      ),
    );

    if (!hasMenu) return cell(action);

    final menu = half(
      height: metrics.ribbonButtonHeight - metrics.ribbonSplitActionHeight,
      lit: menuLit,
      enabled: true,
      onPressed: () =>
          _controller.isOpen ? _controller.close() : _controller.open(),
      corners: BorderRadius.vertical(bottom: Radius.circular(metrics.radius)),
      tooltip: widget.menuTooltip ?? widget.tooltip,
      semanticLabel: widget.menuTooltip ?? widget.tooltip ?? widget.label,
      focusNode: _menu,
      onHover: (over) => setState(() => _onMenu = over),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(child: labelText(lit: menuLit, enabled: true)),
          SizedBox(width: metrics.gap / 4),
          SlateIcon(
            SlateIcons.chevronDown,
            size: metrics.ribbonSplitChevronSize,
            color: ink(enabled: true, lit: menuLit),
          ),
        ],
      ),
    );

    return SlateMenuScope(
      controller: _controller,
      parent: null,
      child: MenuAnchor(
        controller: _controller,
        childFocusNode: _menu,
        style: slateMenuStyle(theme),
        alignmentOffset: Offset(0, metrics.gap / 2),
        menuChildren: <Widget>[
          SlateMenuEscape(controller: _controller),
          ...widget.menuChildren,
        ],
        builder: (context, controller, _) => Container(
          height: metrics.ribbonButtonHeight,
          constraints: BoxConstraints(
            minWidth: metrics.ribbonButtonMinWidth,
            maxWidth: metrics.ribbonButtonMaxWidth,
          ),
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[action, menu],
            ),
          ),
        ),
      ),
    );
  }
}

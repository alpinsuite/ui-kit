import 'package:flutter/material.dart';

import 'slate_focus.dart';
import 'slate_icons.dart';
import 'slate_theme.dart';

/// A large command button for a ribbon group: the glyph over its name.
///
/// The shape a ribbon exists for. A toolbar hides every command behind a glyph
/// and a hover, which works for the dozen a person uses hourly and fails for
/// the hundred they use monthly; a ribbon pays width for the name so the
/// command can be found by reading rather than by remembering.
///
/// Related in spirit to the labelled destinations on a [SlateActivityBar], and
/// deliberately not the same widget: a rail item is a square cell in a vertical
/// strip sized by [SlateMetrics.activityBarWidth], and this is a cell in a
/// horizontal band sized by [SlateMetrics.ribbonButtonHeight]. Sharing them
/// would mean one widget whose height comes from one metric and whose width
/// comes from another depending on which way its parent runs.
///
/// There is no separate toggle widget: a command that is currently in effect —
/// bold, centred, the ruler shown — sets [selected], which is the same contract
/// [SlateIconButton] uses.
class SlateRibbonButton extends StatefulWidget {
  const SlateRibbonButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.selected = false,
    super.key,
  });

  final SlateIconDraw icon;

  /// Drawn under the glyph. A parameter, like every string in this kit, so the
  /// caller owns translation.
  final String label;

  /// Null disables the button, as everywhere in this kit.
  final VoidCallback? onPressed;

  /// Optional, unlike [SlateIconButton.tooltip]: the label is already on the
  /// surface, so a tooltip here is the longer explanation rather than the only
  /// name the control has. When it is absent the label is what a screen reader
  /// announces.
  final String? tooltip;

  /// Whether the command is currently in effect.
  final bool selected;

  @override
  State<SlateRibbonButton> createState() => _SlateRibbonButtonState();
}

class _SlateRibbonButtonState extends State<SlateRibbonButton> {
  bool _hover = false;

  /// Lighter than [SlateIcon]'s default, because the weight is in grid units
  /// and the painter scales the stroke with the glyph. A 1.5 that reads right
  /// at fifteen pixels reads as a marker pen at twenty-six, and a ribbon whose
  /// glyphs are bolder than the ones in the bar above it looks like two icon
  /// sets rather than one.
  static const double _iconWeight = 1.2;

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final palette = theme.palette;
    final metrics = theme.metrics;
    final enabled = widget.onPressed != null;

    Color background = const Color(0x00000000);
    Color label = palette.inkDim;
    Color glyph = palette.inkDim;

    if (!enabled) {
      label = glyph = palette.inkDim.withValues(alpha: 0.4);
    } else if (widget.selected) {
      background = palette.selected;
      label = palette.ink;
      glyph = palette.accent;
    } else if (_hover) {
      background = palette.hover;
      label = glyph = palette.ink;
    }

    Widget button = MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: SlateFocusable(
        onPressed: widget.onPressed,
        borderRadius: BorderRadius.circular(metrics.radius),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Semantics(
            label: widget.tooltip ?? widget.label,
            button: true,
            selected: widget.selected,
            enabled: enabled,
            child: Container(
              height: metrics.ribbonButtonHeight,
              constraints: BoxConstraints(
                minWidth: metrics.ribbonButtonMinWidth,
                maxWidth: metrics.ribbonButtonMaxWidth,
              ),
              padding: EdgeInsets.symmetric(horizontal: metrics.gap / 2),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(metrics.radius),
              ),
              child: Column(
                // Centred in the main axis rather than by an `alignment` on
                // the Container. An alignment makes a box take the *largest*
                // size its constraints allow, so with a maximum width set
                // every command in the band came out exactly that wide —
                // Cut as wide as Clear Formatting, and the glyph adrift in a
                // cell three times the size of its label.
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SlateIcon(
                    widget.icon,
                    size: metrics.ribbonIconSize,
                    color: glyph,
                    weight: _iconWeight,
                  ),
                  SizedBox(height: metrics.gap / 2),
                  Text(
                    widget.label,
                    // Two lines, because the commands worth this much width
                    // are the ones with two-word names, and a ribbon of
                    // ellipsised verbs is a ribbon nobody can read.
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textStyle.copyWith(
                      color: label,
                      fontSize: metrics.smallFontSize,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip case final message?) {
      button = Tooltip(message: message, child: button);
    }
    return button;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'slate_focus.dart';
import 'slate_icons.dart';
import 'slate_menu.dart';
import 'slate_menu_keys.dart';
import 'slate_theme.dart';

/// A value picker that reads as text until you reach for it.
///
/// The trigger has no border and no fill at rest — just the value and a
/// chevron. A bordered, filled box is a heavy shape sitting next to whatever
/// label introduces it, and in a dense options row that weight is what makes
/// the interface look bulky even when the type is the right size. The
/// affordance arrives on hover, where it is actually needed.
class SlateSelect<T> extends StatefulWidget {
  const SlateSelect({
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
    this.minWidth = 0,
    this.styleOf,
    this.onSecondaryTap,
    this.actions = const <Widget>[],
    super.key,
  });

  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  /// How a value's row in the list is written, over the list's own style: a
  /// typeface in itself, a heading as it will look. Its row grows with it. The
  /// trigger stays as it is, being one line of the toolbar it is in.
  ///
  /// The list has a ground of its own, so a colour from anywhere else is best
  /// put through [SlatePalette.legible].
  final TextStyle Function(T value)? styleOf;

  /// A right-click on a value in the list, and where. The list closes first.
  final void Function(T value, Offset globalPosition)? onSecondaryTap;

  /// Rows under the values and apart from them, such as a [SlateMenuItem] for
  /// making a new one.
  final List<Widget> actions;

  /// Set this when several selects sit side by side and should not jump about
  /// as their values change width.
  final double minWidth;

  @override
  State<SlateSelect<T>> createState() => _SlateSelectState<T>();
}

class _SlateSelectState<T> extends State<SlateSelect<T>> {
  final MenuController _controller = MenuController();

  /// The trigger's own focus node, handed to both the focusable wrapper and the
  /// anchor.
  ///
  /// A `MenuAnchor` closes its menu when focus lands outside it, and making the
  /// trigger focusable put a focus node exactly there — so opening the list
  /// from the keyboard would shut it again on the way in. `childFocusNode` is
  /// the framework's answer: it tells the anchor this node is part of the menu,
  /// so focus arriving here is not focus leaving.
  ///
  /// This is not what broke opening by *mouse*; that was the `Stack` in
  /// [SlateFocusable] loosening this control's constraints, and the note there
  /// says so.
  final FocusNode _trigger = FocusNode(debugLabel: 'SlateSelect');
  bool _hover = false;

  @override
  void dispose() {
    _trigger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;

    // The scope wraps the anchor, not the trigger: the value list is an overlay
    // child and inherits from the anchor's ancestors only.
    return SlateMenuScope(
      controller: _controller,
      parent: null,
      child: MenuAnchor(
        controller: _controller,
        childFocusNode: _trigger,
        style: _listStyle(theme),
        onOpen: () => _showCurrent(_controller),
        alignmentOffset: const Offset(0, 4),
        menuChildren: <Widget>[
          SlateMenuEscape(controller: _controller),
          for (final value in widget.values)
            _SelectRow(
              label: widget.labelOf(value),
              selected: value == widget.value,
              style: widget.styleOf?.call(value),
              onPressed: () => widget.onChanged(value),
              onSecondaryTap: widget.onSecondaryTap == null
                  ? null
                  : (at) => widget.onSecondaryTap!(value, at),
            ),
          if (widget.actions.isNotEmpty) const SlateMenuSeparator(),
          ...widget.actions,
        ],
        builder: (context, controller, _) {
          final lit = _hover || controller.isOpen;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            child: SlateFocusable(
              focusNode: _trigger,
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
              borderRadius: BorderRadius.circular(theme.metrics.radius),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                child: Container(
                  height: theme.metrics.controlHeight,
                  constraints: BoxConstraints(minWidth: widget.minWidth),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: lit ? theme.palette.hover : const Color(0x00000000),
                    borderRadius: BorderRadius.circular(theme.metrics.radius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    // The chevron at the end of the width it was given, where
                    // it is in every list box, whatever the value's length.
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          widget.labelOf(widget.value),
                          style: theme.textStyle.copyWith(
                            fontSize: theme.metrics.smallFontSize,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      SlateIcon(
                        SlateIcons.chevronDown,
                        size: 11,
                        color: theme.palette.inkDim,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A [SlateSelect] whose value can be typed as well as chosen.
///
/// For a value with more possibilities than a list can hold and a few that are
/// wanted nearly every time: a font size, a zoom. At rest it looks as the select
/// does; clicked, the value is a field with all of it selected, and the chevron
/// or the down arrow opens the list.
///
/// What is typed counts on Enter, and on leaving the field, so nothing sees the
/// `1` on the way to `12`. Escape puts back what was there, and so does leaving
/// something [parse] makes nothing of.
class SlateCombo<T> extends StatefulWidget {
  const SlateCombo({
    required this.value,
    required this.values,
    required this.labelOf,
    required this.parse,
    required this.onChanged,
    this.width = 46,
    this.inputFormatters,
    this.completes = false,
    super.key,
  });

  final T value;
  final List<T> values;
  final String Function(T value) labelOf;

  /// The value of what was typed, or null for something that is not one.
  final T? Function(String text) parse;

  final ValueChanged<T> onChanged;

  /// Of the whole control. Fixed, because a field that grew with what is typed
  /// in it would push its neighbours along at every key.
  final double width;

  final List<TextInputFormatter>? inputFormatters;

  /// Whether typing the beginning of a value writes the rest of it, selected,
  /// so that going on typing goes over it. For a long list of names.
  final bool completes;

  @override
  State<SlateCombo<T>> createState() => _SlateComboState<T>();
}

class _SlateComboState<T> extends State<SlateCombo<T>> {
  final MenuController _controller = MenuController();
  late final TextEditingController _text = TextEditingController(text: _label);
  late final FocusNode _focus = FocusNode(
    debugLabel: 'SlateCombo',
    onKeyEvent: _onKey,
  )..addListener(_onFocus);
  bool _hover = false;

  /// The value, or the one just handed over that the owner has yet to give back:
  /// leaving the field comes right after Enter, and must not hand it over again.
  late T _value = widget.value;

  String get _label => widget.labelOf(_value);

  @override
  void didUpdateWidget(SlateCombo<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _value = widget.value;
    // Not under somebody's typing.
    if (!_focus.hasFocus && _text.text != _label) _text.text = _label;
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus) {
      _typed = '';
      _text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _text.text.length,
      );
    } else {
      _settle();
    }
    setState(() {});
  }

  /// What has been typed, without what was written after it.
  String _typed = '';

  void _onTyped(String text) {
    // Something taken away is not to be put straight back.
    final grew = text.length > _typed.length;
    _typed = text;
    if (!widget.completes || !grew) return;
    if (_text.selection.extentOffset != text.length) return;
    if (_text.value.composing.isValid) return;
    final begun = text.toLowerCase();
    for (final value in widget.values) {
      final label = widget.labelOf(value);
      if (!label.toLowerCase().startsWith(begun)) continue;
      _text.value = TextEditingValue(
        text: label,
        selection: TextSelection(
          baseOffset: text.length,
          extentOffset: label.length,
        ),
      );
      return;
    }
  }

  /// Takes what is typed for the value, or puts the value back.
  void _settle() {
    if (_text.text == _label) return;
    final typed = widget.parse(_text.text);
    if (typed == null || typed == _value) {
      _text.text = _label;
    } else {
      _take(typed);
    }
  }

  void _take(T value) {
    _value = value;
    // The label of what was understood, which is not always what was typed.
    _text.text = _label;
    widget.onChanged(value);
  }

  /// Back to wherever the focus came from: a document, for a toolbar.
  void _leave() =>
      _focus.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        _text.text = _label;
        _leave();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowUp:
        // From what is typed, which is where the list is to begin.
        setState(() {});
        _controller.open();
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _choose(T value) {
    _take(value);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final metrics = theme.metrics;
    return SlateMenuScope(
      controller: _controller,
      parent: null,
      child: MenuAnchor(
        controller: _controller,
        childFocusNode: _focus,
        style: _listStyle(theme),
        onOpen: () => _showCurrent(_controller),
        alignmentOffset: const Offset(0, 4),
        menuChildren: <Widget>[
          SlateMenuEscape(controller: _controller),
          for (final value in widget.values)
            _SelectRow(
              label: widget.labelOf(value),
              selected:
                  value ==
                  (_focus.hasFocus
                      ? widget.parse(_text.text) ?? widget.value
                      : widget.value),
              onPressed: () => _choose(value),
            ),
        ],
        builder: (context, controller, _) {
          final typing = _focus.hasFocus;
          return MouseRegion(
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            child: Container(
              width: widget.width,
              height: metrics.controlHeight,
              padding: const EdgeInsets.only(left: 5),
              decoration: BoxDecoration(
                color: typing
                    ? theme.palette.field
                    : _hover || controller.isOpen
                    ? theme.palette.hover
                    : const Color(0x00000000),
                border: Border.all(
                  color: typing
                      ? theme.palette.accent
                      : const Color(0x00000000),
                ),
                borderRadius: BorderRadius.circular(metrics.radius),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    // A text field must have one above it, and a control that
                    // needs what the select beside it does not is a trap.
                    child: Material(
                      type: MaterialType.transparency,
                      child: TextField(
                        controller: _text,
                        focusNode: _focus,
                        inputFormatters: widget.inputFormatters,
                        cursorWidth: 1,
                        cursorColor: theme.palette.accent,
                        style: theme.textStyle.copyWith(
                          fontSize: metrics.smallFontSize,
                        ),
                        decoration: const InputDecoration.collapsed(
                          hintText: null,
                        ),
                        // Left to itself it gives the focus to nobody at all.
                        onEditingComplete: () {},
                        onChanged: _onTyped,
                        onSubmitted: (_) {
                          _settle();
                          _leave();
                        },
                      ),
                    ),
                  ),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                      child: SizedBox(
                        width: 18,
                        height: metrics.controlHeight,
                        child: Center(
                          child: SlateIcon(
                            SlateIcons.chevronDown,
                            size: 11,
                            color: theme.palette.inkDim,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// As tall as a list can be and still hang from its control: longer than the
/// window, it was put over the control and the toolbar with it.
MenuStyle _listStyle(SlateThemeData theme) => slateMenuStyle(theme).copyWith(
  maximumSize: const WidgetStatePropertyAll<Size>(Size(double.infinity, 360)),
);

/// Once the rows are laid out, which is after the frame that opens them.
void _showCurrent(MenuController controller) =>
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.isOpen) SlateMenuRows.of(controller).showCurrent();
    });

/// A row in the value list. Tighter than a menu row: it carries a value, not a
/// command with a shortcut.
class _SelectRow extends StatefulWidget {
  const _SelectRow({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.style,
    this.onSecondaryTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final TextStyle? style;
  final ValueChanged<Offset>? onSecondaryTap;

  @override
  State<_SelectRow> createState() => _SelectRowState();
}

class _SelectRowState extends State<_SelectRow> with SlateMenuRow<_SelectRow> {
  @override
  MenuController? menuOf(BuildContext context) =>
      SlateMenuScope.maybeOf(context)?.controller;

  @override
  bool get isCurrent => widget.selected;

  @override
  void choose() {
    SlateMenuScope.maybeOf(context)?.closeAll();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onHover: (_) => onPointerEnter(),
      onExit: (_) => onPointerExit(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: choose,
        onSecondaryTapUp: widget.onSecondaryTap == null
            ? null
            : (details) {
                SlateMenuScope.maybeOf(context)?.closeAll();
                widget.onSecondaryTap!(details.globalPosition);
              },
        child: Container(
          height: widget.style == null ? theme.metrics.compactRowHeight : null,
          constraints: BoxConstraints(
            minWidth: 118,
            minHeight: theme.metrics.compactRowHeight,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 9,
            vertical: widget.style == null ? 0 : 3,
          ),
          color: isLit ? theme.palette.selected : const Color(0x00000000),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  style: theme.textStyle
                      .copyWith(fontSize: theme.metrics.smallFontSize)
                      .merge(widget.style),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.selected)
                SlateIcon(
                  SlateIcons.check,
                  size: 11,
                  color: theme.palette.accent,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

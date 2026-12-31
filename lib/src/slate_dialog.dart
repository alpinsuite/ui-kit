import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'slate_controls.dart';
import 'slate_theme.dart';

/// A dialog drawn as a popover rather than a Material card.
///
/// The shape, border and shadow are the same ones a menu uses, so the two do
/// not read as coming from different applications. The title and the action row
/// are separated by hairlines instead of padding alone, which is what lets the
/// body stay tight without the dialog turning into an undifferentiated block.
///
/// Enter presses the primary action, from anywhere in the dialog that has no
/// better use for it: a field with its own `onSubmitted`, or a control that has
/// been tabbed to, keeps the key.
///
/// Return it from `showDialog`'s builder; it supplies its own [Dialog] wrapper.
class SlateDialog extends StatefulWidget {
  const SlateDialog({
    required this.title,
    required this.content,
    required this.actions,
    this.width = 340,
    super.key,
  });

  final String title;
  final Widget content;

  /// Laid out right-aligned, in the order given. The confirming action goes
  /// last, which is the convention on this platform.
  final List<Widget> actions;

  final double width;

  @override
  State<SlateDialog> createState() => _SlateDialogState();
}

class _SlateDialogState extends State<SlateDialog> {
  final FocusNode _focus = FocusNode(
    debugLabel: 'SlateDialog',
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    // Asked for after the first frame rather than with `autofocus`: the first
    // widget to ask wins, and that would be this one rather than the field a
    // dialog wants typed into.
    // And a microtask later still, because that is when an autofocus lands.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(() {
        if (!mounted) return;
        if (FocusScope.of(context).focusedChild == null) _focus.requestFocus();
      });
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    if (!_focus.hasPrimaryFocus && !_inPlainField()) {
      return KeyEventResult.ignored;
    }
    for (final action in widget.actions.reversed) {
      if (action is! SlateButton || action.kind != SlateButtonKind.primary) {
        continue;
      }
      action.onPressed?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Whether the focus is in one line of text that does nothing with Enter.
  bool _inPlainField() {
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<EditableText>();
    return field != null && field.maxLines == 1 && field.onSubmitted == null;
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _focus, onKeyEvent: _onKey, child: _box(context));

  Widget _box(BuildContext context) {
    final theme = context.slate;
    return Dialog(
      backgroundColor: const Color(0x00000000),
      elevation: 0,
      child: Container(
        width: widget.width,
        decoration: theme.popoverDecoration,
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(theme.metrics.pad + 4, 11, 11, 11),
              child: Text(widget.title, style: theme.titleStyle),
            ),
            const SlateSeparator(),
            // The title and the buttons stay, and what is between them scrolls
            // in a window too short for it. It pushed the buttons out of the
            // window, and there was nothing left to press.
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                padding: EdgeInsets.all(theme.metrics.pad + 4),
                child: widget.content,
              ),
            ),
            const SlateSeparator(),
            Padding(
              padding: const EdgeInsets.all(10),
              // A Wrap, not a Row: a dialog has a fixed width and three
              // buttons with real labels in them do not always fit inside it.
              // A Row overflows — silently in release, and as a stripe of red
              // in debug — where this puts the last button on a second line
              // and stays readable. It behaves exactly like a Row whenever
              // they do fit, which is most of the time.
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: widget.actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A field with its name above it.
///
/// The label sits outside the box rather than floating into its border: a
/// floating label animates, overlaps the outline, and costs vertical space that
/// a compact dialog does not have.
class SlateLabeledField extends StatelessWidget {
  const SlateLabeledField({
    required this.label,
    required this.child,
    super.key,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: theme.dimTextStyle),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

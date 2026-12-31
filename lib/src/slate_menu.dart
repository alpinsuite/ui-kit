import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'slate_icons.dart';
import 'slate_menu_keys.dart';
import 'slate_theme.dart';

/// Gives the rows inside a menu a way to close the menu they are in, and every
/// menu above it.
///
/// The rows are plain widgets rather than `MenuItemButton`s, so that they can
/// be drawn exactly as designed; the trade is that closing becomes their own
/// responsibility. The scope is installed *above* the [MenuAnchor] rather than
/// inside its builder, because the panel is an overlay child and only inherits
/// from the anchor's ancestors.
class SlateMenuScope extends InheritedWidget {
  const SlateMenuScope({
    required this.controller,
    required this.parent,
    required super.child,
    super.key,
  });

  final MenuController controller;

  /// The menu this one opened from, or null for a top-level menu.
  final SlateMenuScope? parent;

  /// Dismisses this menu and the whole chain it hangs off. Choosing a command
  /// in a submenu should put the interface away, not leave its parent standing.
  void closeAll() {
    controller.close();
    parent?.closeAll();
  }

  static SlateMenuScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SlateMenuScope>();

  @override
  bool updateShouldNotify(SlateMenuScope oldWidget) =>
      controller != oldWidget.controller || parent != oldWidget.parent;
}

/// Strips Material's surface off a menu so the kit can draw its own.
MenuStyle slateMenuStyle(SlateThemeData theme) {
  return MenuStyle(
    backgroundColor: WidgetStatePropertyAll<Color>(theme.palette.popover),
    surfaceTintColor: const WidgetStatePropertyAll<Color>(Color(0x00000000)),
    shadowColor: WidgetStatePropertyAll<Color>(theme.palette.shadow),
    elevation: const WidgetStatePropertyAll<double>(8),
    padding: WidgetStatePropertyAll<EdgeInsets>(
      EdgeInsets.symmetric(vertical: theme.metrics.radius),
    ),
    shape: WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.metrics.popoverRadius),
        side: BorderSide(color: theme.palette.border),
      ),
    ),
    visualDensity: VisualDensity.compact,
  );
}

/// Gives an open menu the keyboard, wherever the focus is.
///
/// Escape closes it, the up and down arrows light its rows and Enter chooses the
/// lit one; the right arrow goes into a submenu and the left out of it, and in a
/// [SlateMenuBar] they go to the menus either side.
///
/// Goes among a [MenuAnchor]'s `menuChildren`, takes no room, and works for as
/// long as the panel is showing. It exists because opening a menu with the
/// pointer deliberately leaves the focus where it was — in a document, usually
/// — so the keys go there and `MenuAnchor` never sees them.
///
/// Handled before the focus tree rather than beside it: the same Escape must
/// not also cancel whatever the document was in the middle of, nor the same
/// arrow move its caret.
class SlateMenuEscape extends StatefulWidget {
  const SlateMenuEscape({required this.controller, this.onClose, super.key});

  final MenuController controller;

  /// What closes the menu, for one that no [MenuAnchor] opened.
  final VoidCallback? onClose;

  @override
  State<SlateMenuEscape> createState() => _SlateMenuEscapeState();
}

class _SlateMenuEscapeState extends State<SlateMenuEscape> {
  _MenuBarCoordinator? _bar;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bar = SlateMenuBar._maybeOf(context);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    super.dispose();
  }

  void _close() =>
      widget.onClose == null ? widget.controller.close() : widget.onClose!();

  KeyEventResult _onKey(KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (event is KeyDownEvent) _close();
      return KeyEventResult.handled;
    }
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }

    // The innermost menu that has a lit row is the one being used.
    var rows = SlateMenuRows.of(widget.controller);
    // A panel with something else in it, such as a grid of colours.
    if (rows.isEmpty) return KeyEventResult.ignored;
    MenuController? inner;
    while (true) {
      final next = rows.lit?.submenu;
      if (next == null || !next.isOpen) break;
      final deeper = SlateMenuRows.of(next);
      if (deeper.lit == null) break;
      inner = next;
      rows = deeper;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        rows.move(down: true);
      case LogicalKeyboardKey.arrowUp:
        rows.move(down: false);
      case LogicalKeyboardKey.home:
        rows.moveToEnd(last: false);
      case LogicalKeyboardKey.end:
        rows.moveToEnd(last: true);
      case LogicalKeyboardKey.arrowRight:
        if (rows.lit?.submenu != null) {
          rows.lit!.choose();
        } else {
          _bar?.step(widget.controller, 1);
        }
      case LogicalKeyboardKey.arrowLeft:
        if (inner != null) {
          rows.lit = null;
          inner.close();
        } else {
          _bar?.step(widget.controller, -1);
        }
      case LogicalKeyboardKey.enter ||
          LogicalKeyboardKey.numpadEnter ||
          LogicalKeyboardKey.space:
        // Held down, it would choose again from whatever choosing opened.
        if (event is! KeyDownEvent) break;
        final lit = rows.lit;
        lit == null ? _close() : lit.choose();
      case LogicalKeyboardKey.tab:
        // Nowhere to go: the focus behind the menu is not in use.
        break;
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Lights the first row of a menu that has just been opened, once it has rows.
void _lightFirst(MenuController menu) =>
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (menu.isOpen) SlateMenuRows.of(menu).moveToEnd(last: false);
    });

/// A row of top-level menus that behave as one bar.
///
/// Without the shared state, each menu would be an island: opening File and
/// then sliding onto Edit would do nothing until you clicked again. Every menu
/// bar on every desktop follows the pointer once one of them is open, and an
/// application menu that does not feels broken long before anyone can say why.
///
/// F10 opens the first menu, which is how it is reached without a pointer.
class SlateMenuBar extends StatefulWidget {
  const SlateMenuBar({required this.children, super.key});

  final List<Widget> children;

  static _MenuBarCoordinator? _maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SlateMenuBarScope>()
      ?.coordinator;

  @override
  State<SlateMenuBar> createState() => _SlateMenuBarState();
}

class _MenuBarCoordinator {
  MenuController? _open;

  /// Every menu in the bar, with something to tell where it is.
  final Map<MenuController, BuildContext> menus =
      <MenuController, BuildContext>{};

  List<MenuController> get _inOrder {
    double left(BuildContext context) {
      final box = context.findRenderObject();
      return box is RenderBox && box.hasSize
          ? box.localToGlobal(Offset.zero).dx
          : 0;
    }

    return menus.keys.toList()
      ..sort((a, b) => left(menus[a]!).compareTo(left(menus[b]!)));
  }

  /// Opens the menu [by] places along from [from], going round at the ends.
  void step(MenuController from, int by) {
    final all = _inOrder;
    final at = all.indexOf(from);
    if (at < 0 || all.length < 2) return;
    final next = all[(at + by) % all.length]..open();
    _lightFirst(next);
  }

  void openFirst() {
    final all = _inOrder;
    if (all.isEmpty) return;
    all.first.open();
    _lightFirst(all.first);
  }

  /// True while any menu in the bar is showing, which is what turns hovering
  /// into a menu switch.
  bool get isAnyOpen => _open != null;

  void opened(MenuController controller) {
    if (_open != null && !identical(_open, controller)) _open!.close();
    _open = controller;
  }

  void closed(MenuController controller) {
    if (identical(_open, controller)) _open = null;
  }
}

class _SlateMenuBarState extends State<SlateMenuBar> {
  final _MenuBarCoordinator _coordinator = _MenuBarCoordinator();

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    super.dispose();
  }

  KeyEventResult _onKey(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.f10 ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        // Behind a dialog, the bar is out of reach of the pointer too.
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return KeyEventResult.ignored;
    }
    final open = _coordinator._open;
    open == null ? _coordinator.openFirst() : open.close();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return _SlateMenuBarScope(
      coordinator: _coordinator,
      child: Row(mainAxisSize: MainAxisSize.min, children: widget.children),
    );
  }
}

class _SlateMenuBarScope extends InheritedWidget {
  const _SlateMenuBarScope({required this.coordinator, required super.child});

  final _MenuBarCoordinator coordinator;

  @override
  bool updateShouldNotify(_SlateMenuBarScope oldWidget) =>
      coordinator != oldWidget.coordinator;
}

/// A top-level menu: the label in a bar, and the panel it opens.
class SlateMenuButton extends StatefulWidget {
  const SlateMenuButton({required this.label, required this.items, super.key});

  final String label;

  /// Built lazily, so a menu reflects state that changed since it was last
  /// opened — a recent-files list, or a command that is now unavailable.
  final List<Widget> Function(BuildContext context) items;

  @override
  State<SlateMenuButton> createState() => _SlateMenuButtonState();
}

class _SlateMenuButtonState extends State<SlateMenuButton> {
  final MenuController _controller = MenuController();
  bool _open = false;
  _MenuBarCoordinator? _bar;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bar = SlateMenuBar._maybeOf(context);
    if (identical(bar, _bar)) return;
    _bar?.menus.remove(_controller);
    _bar = bar;
    bar?.menus[_controller] = context;
  }

  @override
  void dispose() {
    _bar?.menus.remove(_controller);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final bar = SlateMenuBar._maybeOf(context);

    return SlateMenuScope(
      controller: _controller,
      parent: null,
      child: MenuAnchor(
        controller: _controller,
        style: slateMenuStyle(theme),
        onOpen: () {
          bar?.opened(_controller);
          setState(() => _open = true);
        },
        onClose: () {
          bar?.closed(_controller);
          if (mounted) setState(() => _open = false);
        },
        menuChildren: <Widget>[
          SlateMenuEscape(controller: _controller),
          Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: widget.items(context),
            ),
          ),
        ],
        builder: (context, controller, _) => _MenuLabel(
          label: widget.label,
          open: _open,
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          onHover: () {
            // Only takes over when the bar is already in use; hovering across a
            // closed menu bar must not open anything.
            if ((bar?.isAnyOpen ?? false) && !controller.isOpen) {
              controller.open();
            }
          },
        ),
      ),
    );
  }
}

class _MenuLabel extends StatefulWidget {
  const _MenuLabel({
    required this.label,
    required this.open,
    required this.onTap,
    required this.onHover,
  });

  final String label;
  final bool open;
  final VoidCallback onTap;
  final VoidCallback onHover;

  @override
  State<_MenuLabel> createState() => _MenuLabelState();
}

class _MenuLabelState extends State<_MenuLabel> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final lit = widget.open || _hover;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() => _hover = true);
        widget.onHover();
      },
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          height: theme.metrics.controlHeight + 6,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: lit ? theme.palette.hover : const Color(0x00000000),
            borderRadius: BorderRadius.circular(theme.metrics.radius),
          ),
          child: Text(widget.label, style: theme.textStyle),
        ),
      ),
    );
  }
}

/// One command in a menu.
class SlateMenuItem extends StatefulWidget {
  const SlateMenuItem({
    required this.label,
    this.shortcut,
    this.onPressed,
    this.checked = false,
    this.closesMenu = true,
    super.key,
  });

  final String label;

  /// Already formatted for display — the kit does not know the platform's
  /// conventions for naming modifier keys, and the app does.
  final String? shortcut;

  /// Null disables the row.
  final VoidCallback? onPressed;

  final bool checked;

  /// False for a toggle the user may want to hit several times.
  final bool closesMenu;

  @override
  State<SlateMenuItem> createState() => _SlateMenuItemState();
}

class _SlateMenuItemState extends State<SlateMenuItem>
    with SlateMenuRow<SlateMenuItem> {
  @override
  MenuController? menuOf(BuildContext context) =>
      SlateMenuScope.maybeOf(context)?.controller;

  @override
  bool get canChoose => widget.onPressed != null;

  @override
  void choose() {
    if (widget.closesMenu) SlateMenuScope.maybeOf(context)?.closeAll();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final enabled = widget.onPressed != null;
    final ink = enabled
        ? theme.palette.ink
        : theme.palette.inkDim.withValues(alpha: 0.55);
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => onPointerEnter(),
      onExit: (_) => onPointerExit(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? choose : null,
        child: Container(
          height: theme.metrics.rowHeight,
          constraints: const BoxConstraints(minWidth: 176),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          color: isLit && enabled
              ? theme.palette.selected
              : const Color(0x00000000),
          child: Row(
            children: <Widget>[
              // The gutter is always there, so a menu with one checked row does
              // not shift the labels of the rows around it.
              SizedBox(
                width: 16,
                child: widget.checked
                    ? SlateIcon(
                        SlateIcons.check,
                        size: 12,
                        color: theme.palette.accent,
                      )
                    : null,
              ),
              Expanded(
                child: Text(
                  widget.label,
                  style: theme.textStyle.copyWith(color: ink),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.shortcut != null) ...<Widget>[
                const SizedBox(width: 18),
                Text(
                  widget.shortcut!,
                  style: theme.dimTextStyle.copyWith(
                    color: enabled
                        ? theme.palette.inkDim
                        : theme.palette.inkDim.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row that opens a nested menu.
class SlateSubmenu extends StatefulWidget {
  const SlateSubmenu({required this.label, required this.items, super.key});

  final String label;
  final List<Widget> Function(BuildContext context) items;

  @override
  State<SlateSubmenu> createState() => _SlateSubmenuState();
}

class _SlateSubmenuState extends State<SlateSubmenu> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    return SlateMenuScope(
      controller: _controller,
      parent: SlateMenuScope.maybeOf(context),
      child: MenuAnchor(
        controller: _controller,
        style: slateMenuStyle(theme),
        alignmentOffset: const Offset(4, -6),
        menuChildren: <Widget>[
          Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: widget.items(context),
            ),
          ),
        ],
        builder: (context, controller, _) => _SubmenuRow(
          label: widget.label,
          opens: controller,
          onEnter: controller.open,
          // Not a toggle. The pointer had to enter the row to click it, and
          // entering already opened the panel — so toggling closed it under
          // everybody who clicks rather than waits.
          onTap: controller.open,
        ),
      ),
    );
  }
}

class _SubmenuRow extends StatefulWidget {
  const _SubmenuRow({
    required this.label,
    required this.opens,
    required this.onEnter,
    required this.onTap,
  });

  final String label;
  final MenuController opens;
  final VoidCallback onEnter;
  final VoidCallback onTap;

  @override
  State<_SubmenuRow> createState() => _SubmenuRowState();
}

class _SubmenuRowState extends State<_SubmenuRow>
    with SlateMenuRow<_SubmenuRow> {
  /// The nearest scope is the menu this opens; the one it is in is the next out.
  @override
  MenuController? menuOf(BuildContext context) =>
      SlateMenuScope.maybeOf(context)?.parent?.controller;

  @override
  MenuController get submenu => widget.opens;

  @override
  void choose() {
    widget.opens.open();
    _lightFirst(widget.opens);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        onPointerEnter();
        // Opening on hover is what makes a menu bar feel quick; a submenu that
        // needs a click reads as broken.
        widget.onEnter();
      },
      onExit: (_) => onPointerExit(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          height: theme.metrics.rowHeight,
          constraints: const BoxConstraints(minWidth: 176),
          padding: const EdgeInsets.only(left: 26, right: 10),
          color: isLit ? theme.palette.selected : const Color(0x00000000),
          child: Row(
            children: <Widget>[
              Expanded(child: Text(widget.label, style: theme.textStyle)),
              const SizedBox(width: 14),
              SlateIcon(
                SlateIcons.chevronRight,
                size: 12,
                color: theme.palette.inkDim,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The hairline between groups of commands.
class SlateMenuSeparator extends StatelessWidget {
  const SlateMenuSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(vertical: theme.metrics.radius),
      color: theme.palette.separator,
    );
  }
}

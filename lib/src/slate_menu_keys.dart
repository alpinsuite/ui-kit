import 'package:flutter/material.dart';

/// The rows of one open menu, and the one that is lit.
///
/// One lit row however it was reached: the pointer lights the row it is over and
/// the arrow keys go on from there. The focus is no part of it, because opening
/// a menu leaves the focus where it was — see `SlateMenuEscape`.
///
/// Kept per [MenuController], because the rows and the widget that hears the keys
/// are cousins in an overlay with only the controller in common.
class SlateMenuRows {
  static final Expando<SlateMenuRows> _all = Expando<SlateMenuRows>();

  static SlateMenuRows of(MenuController menu) =>
      _all[menu] ??= SlateMenuRows();

  final List<SlateMenuRow> _rows = <SlateMenuRow>[];

  bool get isEmpty => _rows.isEmpty;

  SlateMenuRow? get lit => _lit;
  SlateMenuRow? _lit;
  set lit(SlateMenuRow? row) {
    if (identical(row, _lit)) return;
    final before = _lit;
    _lit = row;
    before?._changed();
    row?._changed();
  }

  /// The rows that can be chosen, from the top down.
  List<SlateMenuRow> get _choices =>
      _rows.where((row) => row.canChoose).toList()
        ..sort((a, b) => a._top.compareTo(b._top));

  /// Lights the next row down, or up, going round at the ends.
  ///
  /// With nothing lit it starts from the row that says what is chosen now, and
  /// failing that from the end being come from.
  void move({required bool down}) {
    final rows = _choices;
    if (rows.isEmpty) return;
    final from = lit == null ? -1 : rows.indexOf(lit!);
    final int to;
    if (from >= 0) {
      to = (from + (down ? 1 : -1)) % rows.length;
    } else {
      final current = rows.indexWhere((row) => row.isCurrent);
      to = current >= 0 ? current : (down ? 0 : rows.length - 1);
    }
    _show(rows[to]);
  }

  /// Scrolls to the row that says what is chosen now, for a list that has just
  /// been opened. It is not lit: nobody has gone to it yet.
  void showCurrent() {
    final row = _rows.where((row) => row.isCurrent).firstOrNull;
    if (row == null) return;
    Scrollable.ensureVisible(row.context, alignment: 0.5);
  }

  void moveToEnd({required bool last}) {
    final rows = _choices;
    if (rows.isNotEmpty) _show(last ? rows.last : rows.first);
  }

  void _show(SlateMenuRow row) {
    lit = row;
    // A long menu scrolls, and the lit row can be out of sight.
    for (final edge in <ScrollPositionAlignmentPolicy>[
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row.context, alignmentPolicy: edge);
    }
  }
}

/// A row of a menu, for the state of the widget that draws it.
///
/// The kit's own rows use it. So can an application's, to be reached with the
/// arrow keys like the rest of the menu they are put in.
mixin SlateMenuRow<T extends StatefulWidget> on State<T> {
  SlateMenuRows? _menu;

  /// The menu this row is in, or null for a row standing by itself.
  MenuController? menuOf(BuildContext context);

  /// Whether the keys stop here.
  bool get canChoose => true;

  /// Whether this row says what is chosen at the moment.
  bool get isCurrent => false;

  /// The menu this row opens, if it opens one.
  MenuController? get submenu => null;

  void choose();

  /// Whether to draw this as the row that would be chosen.
  bool get isLit => identical(_menu?.lit, this);

  /// For a `MouseRegion`'s `onHover`, and not its `onEnter`: a menu that opens,
  /// or scrolls, under a pointer at rest puts a row there that nobody pointed
  /// at, and Enter would choose it.
  void onPointerEnter() => _menu?.lit = this;

  void onPointerExit() {
    // A row whose menu is open stays lit: it is where that menu comes from, and
    // the pointer has most likely just gone into it.
    if (isLit && !(submenu?.isOpen ?? false)) _menu?.lit = null;
  }

  double get _top {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero).dy
        : 0;
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final menu = menuOf(context);
    final rows = menu == null ? SlateMenuRows() : SlateMenuRows.of(menu);
    if (menu == null && _menu != null || identical(rows, _menu)) return;
    _leave();
    _menu = rows.._rows.add(this);
  }

  void _leave() {
    final rows = _menu;
    if (rows == null) return;
    rows._rows.remove(this);
    if (identical(rows._lit, this)) rows._lit = null;
  }

  @override
  void dispose() {
    _leave();
    super.dispose();
  }
}

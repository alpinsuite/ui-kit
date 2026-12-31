import 'package:flutter/material.dart';
import 'package:slate_ui/slate_ui.dart';

void main() => runApp(const GalleryApp());

/// A gallery of every widget the kit publishes, in both palettes.
///
/// It doubles as the answer to "what does this look like?" and as a place to
/// see a change without wiring the kit into an application first.
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  bool _dark = true;

  @override
  Widget build(BuildContext context) {
    final theme = _dark
        ? const SlateThemeData.dark()
        : const SlateThemeData.light();

    return MaterialApp(
      title: 'Slate',
      debugShowCheckedModeBanner: false,
      theme: theme.toMaterialTheme(),
      // The kit's own theme is installed above everything that draws, which is
      // exactly how a consuming application should do it.
      builder: (context, child) => SlateTheme(data: theme, child: child!),
      home: _Gallery(
        dark: _dark,
        onBrightnessChanged: (value) => setState(() => _dark = value),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.dark, required this.onBrightnessChanged});

  final bool dark;
  final ValueChanged<bool> onBrightnessChanged;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final TextEditingController _field = TextEditingController(text: 'sketch');

  bool _antialias = true;
  bool _grid = false;
  String _cap = 'Round';
  String _weight = 'Regular';
  String _mode = 'Fill';
  double _size = 12;
  String _lastCommand = 'nothing yet';
  Color? _fontColor = SlateSwatches.hues.first;
  Color? _highlight;
  String _shift = 'Shift cells down';
  List<Color> _recentColors = const <Color>[];
  double _scrollX = 0;
  double _scrollY = 0;
  int _shellCategory = 1;
  String _shellTab = 'a';
  String? _shellPreview = 'b';
  int _labelledCategory = 0;
  String _ribbonTab = 'home';
  bool _ribbonBold = true;
  int _gridRow = 2;
  final Set<int> _collapsed = <int>{};

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _ran(String command) => setState(() => _lastCommand = command);

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final palette = theme.palette;

    return Scaffold(
      backgroundColor: palette.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _windowBar(theme),
          const SlateSeparator(),
          _toolOptionsBar(theme),
          const SlateSeparator(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(theme.metrics.pad + 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _section(theme, 'Buttons'),
                  Wrap(
                    spacing: theme.metrics.gap,
                    runSpacing: theme.metrics.gap,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      SlateButton(
                        label: 'Primary',
                        onPressed: () => _ran('Primary'),
                        kind: SlateButtonKind.primary,
                      ),
                      SlateButton(
                        label: 'Secondary',
                        onPressed: () => _ran('Secondary'),
                      ),
                      SlateButton(
                        label: 'Ghost',
                        onPressed: () => _ran('Ghost'),
                        kind: SlateButtonKind.ghost,
                      ),
                      SlateButton(
                        label: 'With icon',
                        onPressed: () => _ran('With icon'),
                        icon: SlateIcons.copy,
                      ),
                      const SlateButton(label: 'Disabled', onPressed: null),
                    ],
                  ),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Icon buttons'),
                  Wrap(
                    spacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      SlateIconButton(
                        icon: SlateIcons.plus,
                        onPressed: () => _ran('Zoom in'),
                        tooltip: 'Zoom in',
                      ),
                      SlateIconButton(
                        icon: SlateIcons.minus,
                        onPressed: () => _ran('Zoom out'),
                        tooltip: 'Zoom out',
                      ),
                      SlateIconButton(
                        icon: SlateIcons.fitScreen,
                        onPressed: () => _ran('Fit'),
                        tooltip: 'Fit to window',
                        selected: true,
                      ),
                      SlateIconButton(
                        icon: SlateIcons.close,
                        onPressed: () => _ran('Delete'),
                        tooltip: 'Delete',
                        danger: true,
                      ),
                      const SlateIconButton(
                        icon: SlateIcons.search,
                        onPressed: null,
                        tooltip: 'Disabled',
                      ),
                    ],
                  ),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Colour'),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      SlateColorButton(
                        icon: SlateIcons.fontColor,
                        tooltip: 'Font colour',
                        color: _fontColor,
                        onPressed: () => _ran('Apply font colour'),
                        onPicked: (color) {
                          setState(() {
                            _fontColor = color;
                            _recentColors = <Color>[
                              color,
                              ..._recentColors.where((c) => c != color),
                            ];
                          });
                          _ran('Font colour picked');
                        },
                        noColorLabel: 'Automatic',
                        onNoColor: () => setState(() => _fontColor = null),
                        recents: _recentColors,
                        recentsLabel: 'Recent',
                      ),
                      SlateColorButton(
                        icon: SlateIcons.highlight,
                        tooltip: 'Highlight',
                        color: _highlight,
                        onPressed: () => _ran('Apply highlight'),
                        onPicked: (color) => setState(() => _highlight = color),
                        noColorLabel: 'None',
                        onNoColor: () => setState(() => _highlight = null),
                      ),
                      SlateSplitButton(
                        icon: SlateIcons.paste,
                        tooltip: 'Paste',
                        menuTooltip: 'Paste Special',
                        onPressed: () => _ran('Paste'),
                        menuChildren: <Widget>[
                          for (final String what in <String>[
                            'Values',
                            'Formulas',
                            'Formats',
                          ])
                            SlateButton(
                              label: 'Paste $what',
                              onPressed: () => _ran('Paste $what'),
                            ),
                        ],
                      ),
                      // The action half disabled and the list still open-able,
                      // which is the arrangement a paste button wants when the
                      // clipboard is empty.
                      SlateSplitButton(
                        icon: SlateIcons.chartColumn,
                        tooltip: 'Insert chart',
                        onPressed: null,
                        menuChildren: <Widget>[
                          SlateButton(
                            label: 'Column',
                            icon: SlateIcons.chartColumn,
                            onPressed: () => _ran('Column chart'),
                          ),
                          SlateButton(
                            label: 'Pie',
                            icon: SlateIcons.chartPie,
                            onPressed: () => _ran('Pie chart'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Radio group'),
                  SlateRadioGroup<String>(
                    value: _shift,
                    values: const <String>[
                      'Shift cells right',
                      'Shift cells down',
                      'Entire row',
                      'Entire column',
                    ],
                    labelOf: (String v) => v,
                    // One disabled, to show the state: an option that would
                    // split a merge is the case this exists for.
                    enabledOf: (String v) => v != 'Shift cells right',
                    onChanged: (String v) => setState(() => _shift = v),
                  ),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'The whole icon set'),
                  _icons(theme),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Dialog'),
                  SlateButton(
                    label: 'Open a dialog',
                    onPressed: () => _showDialog(context),
                  ),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Shell'),
                  _shell(theme),
                  const SizedBox(height: 24),
                  _section(theme, 'Labelled rail'),
                  _labelledRail(theme),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Ribbon'),
                  _ribbon(theme),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Grid'),
                  _dataGrid(theme),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Scrollbars'),
                  _scrollbars(theme),
                  SizedBox(height: theme.metrics.pad + 8),

                  _section(theme, 'Last command'),
                  Text(_lastCommand, style: theme.dimTextStyle),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Both axes, offset-driven, over a viewport that is not a Scrollable --
  /// which is the case the widget exists for. Hovering is the thing to look at:
  /// the track appears and the thumb firms up only when it is reached for.
  Widget _scrollbars(SlateThemeData theme) {
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    color: theme.palette.panel,
                    alignment: Alignment.center,
                    child: Text(
                      '${_scrollX.round()}, ${_scrollY.round()}',
                      style: theme.dimTextStyle,
                    ),
                  ),
                ),
                SizedBox(
                  height: theme.metrics.scrollbarThickness,
                  child: SlateScrollbar(
                    axis: Axis.horizontal,
                    offset: _scrollX,
                    viewportExtent: 300,
                    contentExtent: 1800,
                    onOffsetChanged: (value) =>
                        setState(() => _scrollX = value),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: theme.metrics.scrollbarThickness,
            height: 120 - theme.metrics.scrollbarThickness,
            child: SlateScrollbar(
              axis: Axis.vertical,
              offset: _scrollY,
              viewportExtent: 110,
              contentExtent: 2400,
              onOffsetChanged: (value) => setState(() => _scrollY = value),
            ),
          ),
        ],
      ),
    );
  }

  /// The grid with an outline in its first column, which is the shape every
  /// consumer wants: a tree that also has columns.
  Widget _dataGrid(SlateThemeData theme) {
    const rows = <(int, String, String, bool)>[
      (0, 'Groundworks', '12d', true),
      (1, 'Excavate', '5d', false),
      (1, 'Pour foundations', '7d', false),
      (0, 'Superstructure', '20d', true),
      (1, 'Frame', '12d', false),
      (1, 'Roof', '8d', false),
    ];

    return Container(
      height: 200,
      decoration: BoxDecoration(
        border: Border.all(color: theme.palette.border),
      ),
      child: SlateDataGrid(
        columns: const <SlateGridColumn>[
          SlateGridColumn(id: 'name', title: 'Name', width: 260),
          SlateGridColumn(id: 'duration', title: 'Duration', width: 90),
          SlateGridColumn(id: 'start', title: 'Start', width: 110),
        ],
        rowCount: rows.length,
        onRowTap: (row) => setState(() => _gridRow = row),
        isRowSelected: (row) => row == _gridRow,
        rowSemanticLabel: (row) => rows[row].$2,
        onColumnResized: (id, width) =>
            setState(() => _lastCommand = '$id ${width.round()}'),
        cellBuilder: (context, row, column) {
          final (depth, name, duration, parent) = rows[row];
          return switch (column.id) {
            'name' => SlateTreeRow(
              depth: depth,
              expanded: parent ? !_collapsed.contains(row) : null,
              onToggle: () => setState(
                () => _collapsed.contains(row)
                    ? _collapsed.remove(row)
                    : _collapsed.add(row),
              ),
              child: Text(name, style: theme.textStyle),
            ),
            'duration' => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(duration, style: theme.textStyle),
            ),
            _ => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text('06.01.2025', style: theme.dimTextStyle),
            ),
          };
        },
      ),
    );
  }

  /// The Word-shaped command band: a strip of tabs, and under it groups of
  /// large buttons with the name of every command on the surface.
  ///
  /// Worth hovering rather than only reading. Bold is a real toggle here, Copy
  /// is disabled the way it is with nothing selected, and the band scrolls
  /// sideways rather than dropping a group when the window is narrow.
  Widget _ribbon(SlateThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.palette.border),
      ),
      child: SlateRibbon(
        selectedId: _ribbonTab,
        onSelected: (String id) => setState(() => _ribbonTab = id),
        trailing: <Widget>[
          SlateIconButton(
            icon: SlateIcons.chevronUp,
            onPressed: () => _ran('Collapse the ribbon'),
            tooltip: 'Collapse the ribbon',
          ),
        ],
        tabs: <SlateRibbonTab>[
          SlateRibbonTab(
            id: 'home',
            label: 'Home',
            body: (_) => Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SlateRibbonGroup(
                  caption: 'Clipboard',
                  children: <Widget>[
                    // The split cell: the glyph pastes, the name and chevron
                    // underneath open the alternatives. Worth hovering -- only
                    // the half under the pointer lights.
                    SlateRibbonSplitButton(
                      icon: SlateIcons.paste,
                      label: 'Paste',
                      tooltip: 'Paste (Ctrl+V)',
                      menuTooltip: 'Paste options',
                      onPressed: () => _ran('Paste'),
                      menuChildren: <Widget>[
                        SlateMenuItem(
                          label: 'Paste',
                          onPressed: () => _ran('Paste'),
                        ),
                        SlateMenuItem(
                          label: 'Paste Special...',
                          onPressed: () => _ran('Paste Special'),
                        ),
                        SlateMenuItem(
                          label: 'Keep Text Only',
                          onPressed: () => _ran('Keep Text Only'),
                        ),
                      ],
                    ),
                    SlateRibbonButton(
                      icon: SlateIcons.cut,
                      label: 'Cut',
                      onPressed: () => _ran('Cut'),
                    ),
                    // Nothing is selected, so there is nothing to copy.
                    const SlateRibbonButton(
                      icon: SlateIcons.copy,
                      label: 'Copy',
                      onPressed: null,
                    ),
                  ],
                ),
                SlateRibbonGroup(
                  caption: 'Font',
                  // The corner control Word puts on Font, Paragraph and the
                  // rest: the band shows the commands worth a click, and this
                  // is the way to everything else.
                  launcher: SlateRibbonLauncher(
                    tooltip: 'Font options',
                    onPressed: () => _ran('Font options'),
                  ),
                  children: <Widget>[
                    SlateRibbonButton(
                      icon: SlateIcons.bold,
                      label: 'Bold',
                      selected: _ribbonBold,
                      onPressed: () =>
                          setState(() => _ribbonBold = !_ribbonBold),
                    ),
                    SlateRibbonButton(
                      icon: SlateIcons.italic,
                      label: 'Italic',
                      onPressed: () => _ran('Italic'),
                    ),
                    SlateRibbonButton(
                      icon: SlateIcons.fontColor,
                      label: 'Font colour',
                      onPressed: () => _ran('Font colour'),
                    ),
                  ],
                ),
                SlateRibbonGroup(
                  caption: 'Paragraph',
                  // Disabled, to show the state: it is still drawn and still
                  // named, because a dialog that cannot be opened yet is a real
                  // state and hiding the launcher teaches the reader it does
                  // not exist.
                  launcher: const SlateRibbonLauncher(
                    tooltip: 'Paragraph options',
                    onPressed: null,
                  ),
                  children: <Widget>[
                    SlateRibbonButton(
                      icon: SlateIcons.alignLeft,
                      label: 'Align left',
                      onPressed: () => _ran('Align left'),
                    ),
                    SlateRibbonButton(
                      icon: SlateIcons.alignCenter,
                      label: 'Centre',
                      onPressed: () => _ran('Centre'),
                    ),
                    SlateRibbonButton(
                      icon: SlateIcons.numberedList,
                      label: 'Numbered list',
                      onPressed: () => _ran('Numbered list'),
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
                      onPressed: () => _ran('Table'),
                    ),
                  ],
                ),
                SlateRibbonGroup(
                  caption: 'Illustrations',
                  children: <Widget>[
                    SlateRibbonButton(
                      icon: SlateIcons.image,
                      label: 'Picture',
                      onPressed: () => _ran('Picture'),
                    ),
                    SlateRibbonButton(
                      icon: SlateIcons.chartColumn,
                      label: 'Chart',
                      onPressed: () => _ran('Chart'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SlateRibbonTab(
            id: 'review',
            label: 'Review',
            body: (_) => Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SlateRibbonGroup(
                  caption: 'Comments',
                  children: <Widget>[
                    SlateRibbonButton(
                      icon: SlateIcons.comment,
                      label: 'New comment',
                      onPressed: () => _ran('New comment'),
                    ),
                    SlateRibbonButton(
                      icon: SlateIcons.trackChanges,
                      label: 'Track changes',
                      onPressed: () => _ran('Track changes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(SlateThemeData theme, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(label.toUpperCase(), style: theme.sectionStyle),
  );

  /// The same rail with its destinations named, and widened to fit the words.
  ///
  /// Worth seeing beside the icons-only one above: the two are the same widget,
  /// and which is right depends entirely on whether the application is opened
  /// every morning or twice a week.
  Widget _labelledRail(SlateThemeData theme) {
    return SlateTheme(
      data: SlateThemeData(
        palette: theme.palette,
        metrics: const SlateMetrics(activityBarWidth: 68),
        fontFamily: theme.fontFamily,
      ),
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          border: Border.all(color: theme.palette.border),
        ),
        child: Row(
          children: <Widget>[
            SlateActivityBar(
              items: const <SlateActivityItem>[
                SlateActivityItem(
                  icon: SlateIcons.list,
                  tooltip: 'Tasks',
                  label: 'Tasks',
                ),
                SlateActivityItem(
                  icon: SlateIcons.gantt,
                  tooltip: 'Timeline',
                  label: 'Timeline',
                ),
                SlateActivityItem(
                  icon: SlateIcons.calendar,
                  tooltip: 'Calendar',
                  label: 'Calendar',
                ),
                SlateActivityItem(
                  icon: SlateIcons.resource,
                  tooltip: 'Resources',
                  label: 'Resources',
                ),
              ],
              selectedIndex: _labelledCategory,
              onSelected: (i) => setState(() => _labelledCategory = i),
              footerItems: const <SlateActivityItem>[
                SlateActivityItem(
                  icon: SlateIcons.settings,
                  tooltip: 'Settings',
                  label: 'Settings',
                ),
              ],
              onFooterSelected: (_) =>
                  setState(() => _lastCommand = 'Settings'),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  /// The window furniture assembled the way an application uses it: a rail, a
  /// titled panel, a draggable divider, document tabs and a status bar. Shown
  /// together rather than one at a time because what matters about these is
  /// whether their edges line up.
  Widget _shell(SlateThemeData theme) {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        border: Border.all(color: theme.palette.border),
      ),
      child: Row(
        children: <Widget>[
          SlateActivityBar(
            items: const <SlateActivityItem>[
              SlateActivityItem(icon: SlateIcons.list, tooltip: 'Tasks'),
              SlateActivityItem(icon: SlateIcons.gantt, tooltip: 'Timeline'),
              SlateActivityItem(icon: SlateIcons.calendar, tooltip: 'Calendar'),
              SlateActivityItem(
                icon: SlateIcons.resource,
                tooltip: 'Resources',
              ),
              SlateActivityItem(
                icon: SlateIcons.warning,
                tooltip: 'Problems',
                badge: '3',
              ),
            ],
            selectedIndex: _shellCategory,
            onSelected: (i) => setState(() => _shellCategory = i),
            footerItems: const <SlateActivityItem>[
              SlateActivityItem(icon: SlateIcons.settings, tooltip: 'Settings'),
            ],
            onFooterSelected: (_) => setState(() => _lastCommand = 'Settings'),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                SlateTabStrip(
                  tabs: <SlateTab>[
                    const SlateTab(id: 'a', label: 'north-wing.plan'),
                    SlateTab(
                      id: 'b',
                      label: 'fit-out.plan',
                      modified: true,
                      preview: _shellPreview == 'b',
                    ),
                  ],
                  selectedId: _shellTab,
                  onSelected: (id) => setState(() => _shellTab = id),
                  onClosed: (id) => setState(() => _lastCommand = 'Close $id'),
                  onPinned: (id) => setState(() {
                    _shellPreview = null;
                    _lastCommand = 'Pin $id';
                  }),
                  closeTooltip: 'Close',
                ),
                Expanded(
                  child: SlateSplitView(
                    initialFraction: 0.34,
                    minStartExtent: 120,
                    minEndExtent: 140,
                    start: SlateSidePanel(
                      title: 'Outline',
                      actions: <Widget>[
                        SlateIconButton(
                          icon: SlateIcons.filter,
                          onPressed: () =>
                              setState(() => _lastCommand = 'Filter'),
                          tooltip: 'Filter',
                        ),
                      ],
                      child: Padding(
                        padding: EdgeInsets.all(theme.metrics.pad),
                        child: Text(
                          'Tree, filters, saved views',
                          style: theme.dimTextStyle,
                        ),
                      ),
                    ),
                    end: ColoredBox(
                      color: theme.palette.background,
                      child: Center(
                        child: Text('Main view', style: theme.dimTextStyle),
                      ),
                    ),
                  ),
                ),
                SlateStatusBar(
                  leading: <Widget>[
                    const SlateStatusItem(label: '128 rows'),
                    const SlateStatusItem(label: '9 on the long path'),
                  ],
                  trailing: <Widget>[
                    SlateStatusItem(
                      label: '3 problems',
                      icon: SlateIcons.warning,
                      emphasis: true,
                      tooltip: 'Show problems',
                      onPressed: () =>
                          setState(() => _lastCommand = 'Problems'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The merged title and menu row, drawn the way a desktop application that
  /// hides the system title bar has to draw it.
  Widget _windowBar(SlateThemeData theme) {
    return Container(
      height: theme.metrics.windowBarHeight,
      color: theme.palette.chrome,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: <Widget>[
          SlateMenuBar(
            children: <Widget>[
              SlateMenuButton(
                label: 'File',
                items: (context) => <Widget>[
                  SlateMenuItem(
                    label: 'New',
                    shortcut: 'Ctrl+N',
                    onPressed: () => _ran('File ▸ New'),
                  ),
                  SlateMenuItem(
                    label: 'Open…',
                    shortcut: 'Ctrl+O',
                    onPressed: () => _ran('File ▸ Open'),
                  ),
                  SlateSubmenu(
                    label: 'Open Recent',
                    items: (context) => <Widget>[
                      for (final name in const <String>[
                        'sketch.png',
                        'mockup.jpg',
                        'icon.svg',
                      ])
                        SlateMenuItem(
                          label: name,
                          onPressed: () => _ran('Opened $name'),
                        ),
                    ],
                  ),
                  const SlateMenuSeparator(),
                  SlateMenuItem(
                    label: 'Save',
                    shortcut: 'Ctrl+S',
                    onPressed: () => _ran('File ▸ Save'),
                  ),
                  // A command with no callback is unavailable, and says so by
                  // greying rather than by disappearing.
                  const SlateMenuItem(label: 'Revert', shortcut: 'Ctrl+R'),
                ],
              ),
              SlateMenuButton(
                label: 'View',
                items: (context) => <Widget>[
                  SlateMenuItem(
                    label: 'Show Grid',
                    shortcut: 'Ctrl+\'',
                    checked: _grid,
                    // A toggle the user may want to hit several times.
                    closesMenu: false,
                    onPressed: () => setState(() => _grid = !_grid),
                  ),
                  const SlateMenuSeparator(),
                  SlateMenuItem(
                    label: 'Dark',
                    checked: widget.dark,
                    closesMenu: false,
                    onPressed: () => widget.onBrightnessChanged(true),
                  ),
                  SlateMenuItem(
                    label: 'Light',
                    checked: !widget.dark,
                    closesMenu: false,
                    onPressed: () => widget.onBrightnessChanged(false),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text('Slate gallery', style: theme.dimTextStyle),
          const Spacer(),
          SlateIconButton(
            icon: widget.dark ? SlateIcons.maximize : SlateIcons.restore,
            onPressed: () => widget.onBrightnessChanged(!widget.dark),
            tooltip: widget.dark ? 'Switch to light' : 'Switch to dark',
          ),
          SlateIconButton(
            icon: SlateIcons.minimize,
            onPressed: () => _ran('Minimize'),
            tooltip: 'Minimize',
          ),
          SlateIconButton(
            icon: SlateIcons.close,
            onPressed: () => _ran('Close'),
            tooltip: 'Close',
            danger: true,
          ),
        ],
      ),
    );
  }

  /// The dense row the kit is really designed for: several controls, all one
  /// height, none of them shouting.
  Widget _toolOptionsBar(SlateThemeData theme) {
    return Container(
      height: theme.metrics.barHeight,
      color: theme.palette.panel,
      padding: EdgeInsets.symmetric(horizontal: theme.metrics.pad),
      child: Row(
        children: <Widget>[
          // The options for the current tool scroll; the text controls stay
          // pinned. A bar this dense will always outgrow a narrow window, and
          // clipping the right-hand controls is worse than scrolling the left.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: _toolOptions(theme),
              ),
            ),
          ),
          SlateIconButton(
            icon: SlateIcons.bold,
            onPressed: () => _ran('Bold'),
            tooltip: 'Bold',
          ),
          SlateIconButton(
            icon: SlateIcons.italic,
            onPressed: () => _ran('Italic'),
            tooltip: 'Italic',
          ),
          SlateIconButton(
            icon: SlateIcons.underline,
            onPressed: () => _ran('Underline'),
            tooltip: 'Underline',
          ),
        ],
      ),
    );
  }

  List<Widget> _toolOptions(SlateThemeData theme) {
    return <Widget>[
      Text('Size', style: theme.dimTextStyle),
      const SizedBox(width: 6),
      SlateSlider(
        value: _size,
        min: 1,
        max: 64,
        onChanged: (value) => setState(() => _size = value),
      ),
      const SizedBox(width: 4),
      SlateCombo<int>(
        value: _size.round(),
        values: const <int>[1, 8, 16, 32, 64],
        labelOf: (value) => '$value',
        parse: (text) {
          final size = int.tryParse(text);
          return size == null || size < 1 || size > 64 ? null : size;
        },
        onChanged: (value) => setState(() => _size = value.toDouble()),
      ),
      SlateSeparator(vertical: true, inset: theme.metrics.gap),
      const SizedBox(width: 4),
      Text('Cap', style: theme.dimTextStyle),
      const SizedBox(width: 4),
      SlateSelect<String>(
        value: _cap,
        values: const <String>['Round', 'Square', 'Butt'],
        labelOf: (value) => value,
        minWidth: 74,
        onChanged: (value) => setState(() => _cap = value),
      ),
      SlateSeparator(vertical: true, inset: theme.metrics.gap),
      const SizedBox(width: 4),
      // Rows in a style of their own, and a command under them.
      SlateSelect<String>(
        value: _weight,
        values: const <String>['Light', 'Regular', 'Bold'],
        labelOf: (value) => value,
        minWidth: 74,
        styleOf: (value) => TextStyle(
          fontSize: 15,
          color: SlatePalette.legible(
            const Color(0xFF0F4761),
            on: theme.palette.popover,
          ),
          fontWeight: switch (value) {
            'Light' => FontWeight.w300,
            'Bold' => FontWeight.w700,
            _ => FontWeight.w400,
          },
        ),
        actions: <Widget>[
          SlateMenuItem(
            label: 'Reset',
            onPressed: () => setState(() => _weight = 'Regular'),
          ),
        ],
        onChanged: (value) => setState(() => _weight = value),
      ),
      SlateSeparator(vertical: true, inset: theme.metrics.gap),
      const SizedBox(width: 4),
      SlateSegmented<String>(
        value: _mode,
        values: const <String>['Fill', 'Stroke', 'Both'],
        labelOf: (value) => value,
        onChanged: (value) => setState(() => _mode = value),
      ),
      SlateSeparator(vertical: true, inset: theme.metrics.gap),
      const SizedBox(width: 4),
      SlateCheckbox(
        value: _antialias,
        label: 'Antialias',
        onChanged: (value) => setState(() => _antialias = value),
      ),
      const SizedBox(width: 12),
      SlateField(controller: _field, width: 130, hint: 'Name'),
      const SizedBox(width: 12),
    ];
  }

  Widget _icons(SlateThemeData theme) {
    const glyphs = <String, SlateIconDraw>{
      'chevronDown': SlateIcons.chevronDown,
      'chevronRight': SlateIcons.chevronRight,
      'chevronUp': SlateIcons.chevronUp,
      'check': SlateIcons.check,
      'close': SlateIcons.close,
      'minimize': SlateIcons.minimize,
      'maximize': SlateIcons.maximize,
      'restore': SlateIcons.restore,
      'search': SlateIcons.search,
      'plus': SlateIcons.plus,
      'minus': SlateIcons.minus,
      'download': SlateIcons.download,
      'copy': SlateIcons.copy,
      'fitScreen': SlateIcons.fitScreen,
      'actualSize': SlateIcons.actualSize,
      'swap': SlateIcons.swap,
      'bold': SlateIcons.bold,
      'italic': SlateIcons.italic,
      'underline': SlateIcons.underline,
      'alignLeft': SlateIcons.alignLeft,
      'alignCenter': SlateIcons.alignCenter,
      'alignRight': SlateIcons.alignRight,
      'palette': SlateIcons.palette,
      'chevronLeft': SlateIcons.chevronLeft,
      'arrowLeft': SlateIcons.arrowLeft,
      'arrowRight': SlateIcons.arrowRight,
      'undo': SlateIcons.undo,
      'redo': SlateIcons.redo,
      'zoomIn': SlateIcons.zoomIn,
      'zoomOut': SlateIcons.zoomOut,
      'sidebar': SlateIcons.sidebar,
      'splitWindow': SlateIcons.splitWindow,
      'dialogLauncher': SlateIcons.dialogLauncher,
      'tiles': SlateIcons.tiles,
      'list': SlateIcons.list,
      'rotateRight': SlateIcons.rotateRight,
      'rotateLeft': SlateIcons.rotateLeft,
      'trash': SlateIcons.trash,
      'file': SlateIcons.file,
      'folder': SlateIcons.folder,
      'save': SlateIcons.save,
      'print': SlateIcons.print,
      'lock': SlateIcons.lock,
      'info': SlateIcons.info,
      'pencil': SlateIcons.pencil,
      'layers': SlateIcons.layers,
      'eye': SlateIcons.eye,
      'signature': SlateIcons.signature,
      'textCursor': SlateIcons.textCursor,
      'calendar': SlateIcons.calendar,
      'gantt': SlateIcons.gantt,
      'milestone': SlateIcons.milestone,
      'resource': SlateIcons.resource,
      'baseline': SlateIcons.baseline,
      'warning': SlateIcons.warning,
      'report': SlateIcons.report,
      'settings': SlateIcons.settings,
      'link': SlateIcons.link,
      'paperclip': SlateIcons.paperclip,
      'filter': SlateIcons.filter,
      'indentIncrease': SlateIcons.indentIncrease,
      'indentDecrease': SlateIcons.indentDecrease,
      'criticalPath': SlateIcons.criticalPath,
      'play': SlateIcons.play,
      'pause': SlateIcons.pause,
      'volume': SlateIcons.volume,
      'volumeOff': SlateIcons.volumeOff,
      'strikethrough': SlateIcons.strikethrough,
      'numberedList': SlateIcons.numberedList,
      'multilevelList': SlateIcons.multilevelList,
      'alignJustify': SlateIcons.alignJustify,
      'table': SlateIcons.table,
      'image': SlateIcons.image,
      'caption': SlateIcons.caption,
      'pageBreak': SlateIcons.pageBreak,
      'header': SlateIcons.header,
      'footer': SlateIcons.footer,
      'pageNumber': SlateIcons.pageNumber,
      'margins': SlateIcons.margins,
      'orientation': SlateIcons.orientation,
      'pageWidth': SlateIcons.pageWidth,
      'bookmark': SlateIcons.bookmark,
      'crossReference': SlateIcons.crossReference,
      'symbol': SlateIcons.symbol,
      'fontColor': SlateIcons.fontColor,
      'changeCase': SlateIcons.changeCase,
      'highlight': SlateIcons.highlight,
      'comment': SlateIcons.comment,
      'trackChanges': SlateIcons.trackChanges,
      'findReplace': SlateIcons.findReplace,
      'lineSpacing': SlateIcons.lineSpacing,
      'superscript': SlateIcons.superscript,
      'subscript': SlateIcons.subscript,
      'paintFormat': SlateIcons.paintFormat,
      'heading': SlateIcons.heading,
      'pilcrow': SlateIcons.pilcrow,
      'ruler': SlateIcons.ruler,
      'clearFormat': SlateIcons.clearFormat,
      'cursor': SlateIcons.cursor,
      'regionSelect': SlateIcons.regionSelect,
      'monitor': SlateIcons.monitor,
      'camera': SlateIcons.camera,
      'timer': SlateIcons.timer,
      'crop': SlateIcons.crop,
      'rectangle': SlateIcons.rectangle,
      'ellipse': SlateIcons.ellipse,
      'line': SlateIcons.line,
      'arrow': SlateIcons.arrow,
      'blur': SlateIcons.blur,
      'pixelate': SlateIcons.pixelate,
      'stepBadge': SlateIcons.stepBadge,
      'upload': SlateIcons.upload,
      'envelope': SlateIcons.envelope,
      'person': SlateIcons.person,
      'reply': SlateIcons.reply,
      'send': SlateIcons.send,
      'flag': SlateIcons.flag,
      'paste': SlateIcons.paste,
      'cut': SlateIcons.cut,
      'borders': SlateIcons.borders,
      'bordersOutline': SlateIcons.bordersOutline,
      'bordersNone': SlateIcons.bordersNone,
      'fillColor': SlateIcons.fillColor,
      'cellAlignTop': SlateIcons.cellAlignTop,
      'cellAlignMiddle': SlateIcons.cellAlignMiddle,
      'cellAlignBottom': SlateIcons.cellAlignBottom,
      'wrapText': SlateIcons.wrapText,
      'mergeCells': SlateIcons.mergeCells,
      'unmergeCells': SlateIcons.unmergeCells,
      'percent': SlateIcons.percent,
      'currency': SlateIcons.currency,
      'commaStyle': SlateIcons.commaStyle,
      'decimalIncrease': SlateIcons.decimalIncrease,
      'decimalDecrease': SlateIcons.decimalDecrease,
      'sigma': SlateIcons.sigma,
      'fx': SlateIcons.fx,
      'sortAscending': SlateIcons.sortAscending,
      'sortDescending': SlateIcons.sortDescending,
      'insertRow': SlateIcons.insertRow,
      'deleteRow': SlateIcons.deleteRow,
      'insertColumn': SlateIcons.insertColumn,
      'deleteColumn': SlateIcons.deleteColumn,
      'freezePanes': SlateIcons.freezePanes,
      'gridlines': SlateIcons.gridlines,
      'tableHeaderRow': SlateIcons.tableHeaderRow,
      'chartColumn': SlateIcons.chartColumn,
      'chartBar': SlateIcons.chartBar,
      'chartLine': SlateIcons.chartLine,
      'chartArea': SlateIcons.chartArea,
      'chartScatter': SlateIcons.chartScatter,
      'chartPie': SlateIcons.chartPie,
      'chartDoughnut': SlateIcons.chartDoughnut,
      'chartRadar': SlateIcons.chartRadar,
    };

    return Wrap(
      spacing: theme.metrics.gap,
      runSpacing: theme.metrics.gap,
      children: <Widget>[
        for (final entry in glyphs.entries)
          SizedBox(
            // Wide enough for the longest glyph name; a truncated label in a
            // reference sheet defeats the point of the sheet.
            width: 96,
            child: Column(
              children: <Widget>[
                SlateIcon(entry.value, size: 20),
                const SizedBox(height: 4),
                Text(
                  entry.key,
                  style: theme.dimTextStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _showDialog(BuildContext context) async {
    final width = TextEditingController(text: '800');
    final height = TextEditingController(text: '600');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => SlateDialog(
        title: 'Resize Image',
        content: Row(
          children: <Widget>[
            Expanded(
              child: SlateLabeledField(
                label: 'Width',
                child: SlateField(controller: width),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SlateLabeledField(
                label: 'Height',
                child: SlateField(controller: height),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          SlateButton(
            label: 'Cancel',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          SlateButton(
            label: 'Resize',
            onPressed: () => Navigator.of(context).pop(true),
            kind: SlateButtonKind.primary,
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      _ran('Resized to ${width.text}×${height.text}');
    }
    width.dispose();
    height.dispose();
  }
}

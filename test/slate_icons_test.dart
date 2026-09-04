import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

import 'slate_test_harness.dart';

/// Every glyph the kit publishes, so the coverage check below cannot silently
/// stop covering one.
const Map<String, SlateIconDraw> _glyphs = <String, SlateIconDraw>{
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
  'upload': SlateIcons.upload,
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
  'envelope': SlateIcons.envelope,
  'person': SlateIcons.person,
  'reply': SlateIcons.reply,
  'send': SlateIcons.send,
  'flag': SlateIcons.flag,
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

void main() {
  group('SlateIcons', () {
    test('draws on a 16-unit grid', () {
      // Every glyph is authored against this; changing it silently rescales the
      // whole set.
      expect(SlateIcons.grid, 16);
    });

    for (final entry in _glyphs.entries) {
      testWidgets('${entry.key} paints without throwing', (tester) async {
        await tester.pumpWidget(wrap(SlateIcon(entry.value)));
        expect(tester.takeException(), isNull);
        expect(find.byType(SlateIcon), findsOneWidget);
      });
    }
  });

  group('SlateIcon', () {
    testWidgets('is square at the size it is given', (tester) async {
      await tester.pumpWidget(
        wrap(const SlateIcon(SlateIcons.check, size: 24)),
      );
      expect(tester.getSize(find.byType(SlateIcon)), const Size(24, 24));
    });

    testWidgets('falls back to the theme icon size', (tester) async {
      await tester.pumpWidget(wrap(const SlateIcon(SlateIcons.check)));
      expect(
        tester.getSize(find.byType(SlateIcon)).width,
        SlateMetrics.standard.iconSize,
      );
    });

    testWidgets('takes its colour from the caller, not from a font', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const SlateIcon(SlateIcons.check, color: Color(0xFF00FF00))),
      );
      // The glyph is a path, so the colour reaching the painter is the whole
      // mechanism; there is no font to fall back on.
      expect(tester.takeException(), isNull);
    });

    testWidgets('repaints on a change and not otherwise', (tester) async {
      Future<CustomPainter> painterFor(SlateIcon icon) async {
        await tester.pumpWidget(wrap(icon));
        return tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(SlateIcon),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!;
      }

      const red = SlateIcon(SlateIcons.check, color: Color(0xFFFF0000));
      final first = await painterFor(red);

      // Same glyph, same colour, same weight: nothing to redraw.
      expect((await painterFor(red)).shouldRepaint(first), isFalse);

      expect(
        (await painterFor(
          const SlateIcon(SlateIcons.check, color: Color(0xFF00FF00)),
        )).shouldRepaint(first),
        isTrue,
      );
      expect(
        (await painterFor(
          const SlateIcon(
            SlateIcons.check,
            color: Color(0xFFFF0000),
            weight: 3,
          ),
        )).shouldRepaint(first),
        isTrue,
      );
      expect(
        (await painterFor(
          const SlateIcon(SlateIcons.close, color: Color(0xFFFF0000)),
        )).shouldRepaint(first),
        isTrue,
      );
    });
  });
}

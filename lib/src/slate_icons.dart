import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'slate_theme.dart';

/// Draws one icon into a 16x16 box. [stroke] is pre-configured; a glyph that
/// wants a fill sets `style` on its own copy.
typedef SlateIconDraw = void Function(Canvas canvas, Paint stroke);

/// A thin, uniform icon set drawn as paths rather than shipped as a font.
///
/// Every glyph lives on the same 16-unit grid with the same stroke weight, so
/// the set stays coherent as it grows, scales without a second asset, and takes
/// its colour from the caller. That uniformity is most of what makes an editor
/// interface feel like one piece of software.
abstract final class SlateIcons {
  /// The grid every glyph is drawn on.
  static const double grid = 16;

  static void chevronDown(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(4.5, 6.5)
        ..lineTo(8, 10)
        ..lineTo(11.5, 6.5),
      stroke,
    );
  }

  static void chevronRight(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(6.5, 4.5)
        ..lineTo(10, 8)
        ..lineTo(6.5, 11.5),
      stroke,
    );
  }

  static void chevronUp(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(4.5, 9.5)
        ..lineTo(8, 6)
        ..lineTo(11.5, 9.5),
      stroke,
    );
  }

  static void check(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(3.5, 8.5)
        ..lineTo(6.5, 11.5)
        ..lineTo(12.5, 4.5),
      stroke,
    );
  }

  static void close(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(4, 4), const Offset(12, 12), stroke)
      ..drawLine(const Offset(12, 4), const Offset(4, 12), stroke);
  }

  static void minimize(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(3.5, 8), const Offset(12.5, 8), stroke);
  }

  static void maximize(Canvas canvas, Paint stroke) {
    canvas.drawRect(const Rect.fromLTWH(4, 4, 8, 8), stroke);
  }

  static void restore(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTWH(3.5, 5.5, 7, 7), stroke)
      ..drawPath(
        Path()
          ..moveTo(5.8, 5.5)
          ..lineTo(5.8, 3.5)
          ..lineTo(12.5, 3.5)
          ..lineTo(12.5, 10.2)
          ..lineTo(10.5, 10.2),
        stroke,
      );
  }

  static void search(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(7, 7), 4, stroke)
      ..drawLine(const Offset(10, 10), const Offset(13.5, 13.5), stroke);
  }

  static void plus(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(8, 3.5), const Offset(8, 12.5), stroke)
      ..drawLine(const Offset(3.5, 8), const Offset(12.5, 8), stroke);
  }

  static void minus(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(3.5, 8), const Offset(12.5, 8), stroke);
  }

  /// An arrow out of a tray: something local is going somewhere else.
  ///
  /// The mirror of [download] — same tray, arrow reversed — because the pair is
  /// only legible as a pair. An upload drawn with a different tray reads as a
  /// different kind of action.
  static void upload(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(8, 10)
          ..lineTo(8, 2.5)
          ..moveTo(4.5, 6)
          ..lineTo(8, 2.5)
          ..lineTo(11.5, 6),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(3, 11.5)
          ..lineTo(3, 13.5)
          ..lineTo(13, 13.5)
          ..lineTo(13, 11.5),
        stroke,
      );
  }

  /// An arrow into a tray: something newer is available.
  static void download(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(8, 2.5)
          ..lineTo(8, 10)
          ..moveTo(4.5, 6.5)
          ..lineTo(8, 10)
          ..lineTo(11.5, 6.5),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(3, 11.5)
          ..lineTo(3, 13.5)
          ..lineTo(13, 13.5)
          ..lineTo(13, 11.5),
        stroke,
      );
  }

  static void copy(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTWH(5.5, 5.5, 7, 7), stroke)
      ..drawPath(
        Path()
          ..moveTo(10.5, 3.5)
          ..lineTo(3.5, 3.5)
          ..lineTo(3.5, 10.5),
        stroke,
      );
  }

  /// Fit the image to the window: a frame with arrows pointing outward.
  static void fitScreen(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(3, 6)
          ..lineTo(3, 3)
          ..lineTo(6, 3),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(10, 3)
          ..lineTo(13, 3)
          ..lineTo(13, 6),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(13, 10)
          ..lineTo(13, 13)
          ..lineTo(10, 13),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(6, 13)
          ..lineTo(3, 13)
          ..lineTo(3, 10),
        stroke,
      );
  }

  /// Actual size: a frame with a 1:1 mark inside.
  static void actualSize(Canvas canvas, Paint stroke) {
    canvas.drawRect(const Rect.fromLTWH(2.5, 3.5, 11, 9), stroke);
    canvas.drawLine(const Offset(6.5, 6.5), const Offset(6.5, 9.5), stroke);
    canvas.drawLine(const Offset(9.5, 6.5), const Offset(9.5, 9.5), stroke);
  }

  /// Swap two things: two arrows head to tail.
  static void swap(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(3, 6), const Offset(12, 6), stroke)
      ..drawPath(
        Path()
          ..moveTo(10, 4)
          ..lineTo(12.5, 6)
          ..lineTo(10, 8),
        stroke,
      )
      ..drawLine(const Offset(13, 10), const Offset(4, 10), stroke)
      ..drawPath(
        Path()
          ..moveTo(6, 8)
          ..lineTo(3.5, 10)
          ..lineTo(6, 12),
        stroke,
      );
  }

  // Text formatting. Letterforms rather than abstractions, because that is what
  // every editor uses and recognition beats novelty for a control this common.

  static void bold(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(5, 3.5)
        ..lineTo(9, 3.5)
        ..cubicTo(11.7, 3.5, 11.7, 8, 9, 8)
        ..lineTo(5, 8)
        ..lineTo(5, 3.5)
        ..moveTo(5, 8)
        ..lineTo(9.6, 8)
        ..cubicTo(12.5, 8, 12.5, 12.5, 9.6, 12.5)
        ..lineTo(5, 12.5)
        ..lineTo(5, 8),
      stroke,
    );
  }

  static void italic(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(6.5, 3.5), const Offset(12.5, 3.5), stroke)
      ..drawLine(const Offset(3.5, 12.5), const Offset(9.5, 12.5), stroke)
      ..drawLine(const Offset(9.5, 3.5), const Offset(6.5, 12.5), stroke);
  }

  static void underline(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(4.5, 3)
          ..lineTo(4.5, 7.5)
          ..cubicTo(4.5, 12.4, 11.5, 12.4, 11.5, 7.5)
          ..lineTo(11.5, 3),
        stroke,
      )
      ..drawLine(const Offset(3.5, 13.2), const Offset(12.5, 13.2), stroke);
  }

  static void alignLeft(Canvas canvas, Paint stroke) =>
      _alignRows(canvas, stroke, -1);

  static void alignCenter(Canvas canvas, Paint stroke) =>
      _alignRows(canvas, stroke, 0);

  static void alignRight(Canvas canvas, Paint stroke) =>
      _alignRows(canvas, stroke, 1);

  /// Four lines of "text", every other one short. [side] is -1 for left, 0 for
  /// centred, 1 for right — which is the only thing that differs between the
  /// three glyphs.
  static void _alignRows(Canvas canvas, Paint stroke, int side) {
    const full = 10.0;
    const short = 6.5;
    for (var row = 0; row < 4; row++) {
      final width = row.isEven ? full : short;
      final left = switch (side) {
        -1 => 3.0,
        0 => 3.0 + (full - width) / 2,
        _ => 3.0 + (full - width),
      };
      final y = 4.0 + row * 2.7;
      canvas.drawLine(Offset(left, y), Offset(left + width, y), stroke);
    }
  }

  static void palette(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..addArc(
          const Rect.fromLTWH(2.5, 2.5, 11, 11),
          -math.pi / 2,
          math.pi * 1.6,
        )
        ..lineTo(9.5, 11)
        ..lineTo(11.5, 13),
      stroke,
    );
    final dot = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(6, 6), 1, dot);
    canvas.drawCircle(const Offset(9.6, 5.4), 1, dot);
  }

  // Navigation.

  static void chevronLeft(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(9.5, 4.5)
        ..lineTo(6, 8)
        ..lineTo(9.5, 11.5),
      stroke,
    );
  }

  static void arrowLeft(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(13, 8), const Offset(3, 8), stroke)
      ..drawPath(
        Path()
          ..moveTo(7, 4)
          ..lineTo(3, 8)
          ..lineTo(7, 12),
        stroke,
      );
  }

  static void arrowRight(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(3, 8), const Offset(13, 8), stroke)
      ..drawPath(
        Path()
          ..moveTo(9, 4)
          ..lineTo(13, 8)
          ..lineTo(9, 12),
        stroke,
      );
  }

  /// An arrow doubling back on itself.
  static void undo(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(6, 4.5)
          ..lineTo(2.8, 7.5)
          ..lineTo(6, 10.5),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(2.8, 7.5)
          ..lineTo(9.3, 7.5)
          ..cubicTo(12.8, 7.5, 12.8, 13, 8.8, 13),
        stroke,
      );
  }

  static void redo(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(10, 4.5)
          ..lineTo(13.2, 7.5)
          ..lineTo(10, 10.5),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(13.2, 7.5)
          ..lineTo(6.7, 7.5)
          ..cubicTo(3.2, 7.5, 3.2, 13, 7.2, 13),
        stroke,
      );
  }

  // Zoom. The magnifier is [search]'s, so the three read as one family.

  static void zoomIn(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(7, 7), 4, stroke)
      ..drawLine(const Offset(10, 10), const Offset(13.5, 13.5), stroke)
      ..drawLine(const Offset(4.9, 7), const Offset(9.1, 7), stroke)
      ..drawLine(const Offset(7, 4.9), const Offset(7, 9.1), stroke);
  }

  static void zoomOut(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(7, 7), 4, stroke)
      ..drawLine(const Offset(10, 10), const Offset(13.5, 13.5), stroke)
      ..drawLine(const Offset(4.9, 7), const Offset(9.1, 7), stroke);
  }

  // Panels and layout.

  /// A frame with a rule near one edge: a collapsible side panel.
  static void sidebar(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTWH(2.5, 3.5, 11, 9), stroke)
      ..drawLine(const Offset(6.5, 3.5), const Offset(6.5, 12.5), stroke);
  }

  /// A window cut in two across the middle, with the splitter itself filled.
  ///
  /// The bar is the glyph. A frame with a plain rule through it is [sidebar]
  /// turned on its side, and — more to the point — it is one line away from
  /// [freezePanes], which is a frame ruled both ways with a corner filled.
  /// Splitting a window makes a grabbable bar appear between two views of the
  /// same document, so the bar is drawn as the solid thing it is, and the two
  /// panes read as two views rather than as two rows of a table.
  static void splitWindow(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(2.5, 2.6, 13.5, 13.4), stroke)
      ..drawRect(
        const Rect.fromLTRB(2.5, 7.1, 13.5, 8.9),
        Paint()
          ..color = stroke.color
          ..isAntiAlias = true,
      );
  }

  /// A diagonal arrow out of the corner: the mark on the control that opens a
  /// ribbon group's full dialog.
  ///
  /// Drawn at about twelve pixels rather than fifteen, because it lives inside
  /// a caption row, and three strokes is all that survives there. Word's own
  /// launcher adds a corner bracket behind the arrow; at this size the bracket
  /// runs into the arrow's tail and the pair reads as a squiggle, which is
  /// worse than an arrow on its own says less.
  static void dialogLauncher(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(4.6, 4.6), const Offset(11.4, 11.4), stroke)
      ..drawPath(
        Path()
          ..moveTo(11.4, 6.8)
          ..lineTo(11.4, 11.4)
          ..lineTo(6.8, 11.4),
        stroke,
      );
  }

  /// Four tiles: a thumbnail grid. Not `grid`, which is the 16-unit
  /// authoring grid every glyph is drawn against.
  static void tiles(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTWH(2.5, 2.5, 5, 5), stroke)
      ..drawRect(const Rect.fromLTWH(8.5, 2.5, 5, 5), stroke)
      ..drawRect(const Rect.fromLTWH(2.5, 8.5, 5, 5), stroke)
      ..drawRect(const Rect.fromLTWH(8.5, 8.5, 5, 5), stroke);
  }

  /// Bulleted rows: an outline or a list of items.
  static void list(Canvas canvas, Paint stroke) {
    final dot = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    for (final y in const <double>[4.5, 8, 11.5]) {
      canvas
        ..drawCircle(Offset(3.6, y), 0.9, dot)
        ..drawLine(Offset(6.4, y), Offset(13, y), stroke);
    }
  }

  // Page operations.

  static void rotateRight(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()..addArc(
          const Rect.fromLTWH(3, 3, 10, 10),
          -math.pi * 0.35,
          math.pi * 1.7,
        ),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(9.9, 2.4)
          ..lineTo(13.3, 4.4)
          ..lineTo(10.2, 6.7),
        stroke,
      );
  }

  static void rotateLeft(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()..addArc(
          const Rect.fromLTWH(3, 3, 10, 10),
          math.pi * 1.35,
          -math.pi * 1.7,
        ),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(6.1, 2.4)
          ..lineTo(2.7, 4.4)
          ..lineTo(5.8, 6.7),
        stroke,
      );
  }

  static void trash(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(2.5, 4.5), const Offset(13.5, 4.5), stroke)
      ..drawPath(
        Path()
          ..moveTo(6, 4.5)
          ..lineTo(6, 2.8)
          ..lineTo(10, 2.8)
          ..lineTo(10, 4.5),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(4.1, 4.5)
          ..lineTo(4.9, 13.2)
          ..lineTo(11.1, 13.2)
          ..lineTo(11.9, 4.5),
        stroke,
      )
      ..drawLine(const Offset(6.7, 6.9), const Offset(6.9, 11.1), stroke)
      ..drawLine(const Offset(9.3, 6.9), const Offset(9.1, 11.1), stroke);
  }

  /// A sheet with a folded corner.
  static void file(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(3.5, 2.5)
          ..lineTo(9.5, 2.5)
          ..lineTo(12.5, 5.5)
          ..lineTo(12.5, 13.5)
          ..lineTo(3.5, 13.5)
          ..close(),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(9.5, 2.5)
          ..lineTo(9.5, 5.5)
          ..lineTo(12.5, 5.5),
        stroke,
      );
  }

  static void folder(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(2.5, 12.5)
        ..lineTo(2.5, 3.5)
        ..lineTo(6.4, 3.5)
        ..lineTo(7.9, 5.5)
        ..lineTo(13.5, 5.5)
        ..lineTo(13.5, 12.5)
        ..close(),
      stroke,
    );
  }

  /// A diskette. Deliberately not the arrow-into-a-tray of [download], which
  /// already means "something newer is available" in this set.
  static void save(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(3, 12.8)
          ..lineTo(3, 3.2)
          ..lineTo(10.6, 3.2)
          ..lineTo(13, 5.6)
          ..lineTo(13, 12.8)
          ..close(),
        stroke,
      )
      ..drawRect(const Rect.fromLTWH(5.6, 3.2, 4.6, 3.1), stroke)
      ..drawRect(const Rect.fromLTWH(5.2, 9, 5.6, 3.8), stroke);
  }

  static void print(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(4.5, 6.2)
          ..lineTo(4.5, 2.5)
          ..lineTo(11.5, 2.5)
          ..lineTo(11.5, 6.2),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(4.5, 11.2)
          ..lineTo(2.5, 11.2)
          ..lineTo(2.5, 6.2)
          ..lineTo(13.5, 6.2)
          ..lineTo(13.5, 11.2)
          ..lineTo(11.5, 11.2),
        stroke,
      )
      ..drawRect(const Rect.fromLTWH(4.5, 9.4, 7, 4.1), stroke);
  }

  // State.

  static void lock(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTWH(3.5, 7.2, 9, 6.3), stroke)
      ..drawPath(
        Path()
          ..moveTo(5.6, 7.2)
          ..lineTo(5.6, 5.6)
          ..arcToPoint(
            const Offset(10.4, 5.6),
            radius: const Radius.circular(2.4),
          )
          ..lineTo(10.4, 7.2),
        stroke,
      );
  }

  static void info(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(8, 8), 5.5, stroke)
      ..drawLine(const Offset(8, 7.2), const Offset(8, 11.2), stroke)
      ..drawCircle(
        const Offset(8, 4.9),
        0.85,
        Paint()
          ..color = stroke.color
          ..style = PaintingStyle.fill,
      );
  }

  // Editing.

  static void pencil(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(2.8, 13.2)
          ..lineTo(3.9, 9.9)
          ..lineTo(10.6, 3.2)
          ..lineTo(12.8, 5.4)
          ..lineTo(6.1, 12.1)
          ..close(),
        stroke,
      )
      ..drawLine(const Offset(9.5, 4.3), const Offset(11.7, 6.5), stroke);
  }

  /// Stacked sheets seen at an angle: combining several things into one.
  static void layers(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(8, 2)
          ..lineTo(13.5, 5)
          ..lineTo(8, 8)
          ..lineTo(2.5, 5)
          ..close(),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(2.5, 8)
          ..lineTo(8, 11)
          ..lineTo(13.5, 8),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(2.5, 11)
          ..lineTo(8, 14)
          ..lineTo(13.5, 11),
        stroke,
      );
  }

  static void eye(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(1.8, 8)
          ..quadraticBezierTo(8, 2.6, 14.2, 8)
          ..quadraticBezierTo(8, 13.4, 1.8, 8)
          ..close(),
        stroke,
      )
      ..drawCircle(const Offset(8, 8), 2.2, stroke);
  }

  /// A written mark over a rule.
  static void signature(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(3, 10.8)
          ..cubicTo(4.5, 3.2, 6.6, 2.4, 6.9, 5.6)
          ..cubicTo(7.2, 9, 4.8, 11.2, 6.4, 10.2)
          ..cubicTo(8.2, 9.1, 9.6, 6.6, 12.8, 6.6),
        stroke,
      )
      ..drawLine(const Offset(2.5, 13.2), const Offset(13.5, 13.2), stroke);
  }

  /// An I-beam: the text selection tool.
  static void textCursor(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(8, 3.5), const Offset(8, 12.5), stroke)
      ..drawLine(const Offset(6, 3.5), const Offset(10, 3.5), stroke)
      ..drawLine(const Offset(6, 12.5), const Offset(10, 12.5), stroke);
  }

  // Planning and scheduling. A tool that shows work over time needs a vocabulary
  // for it, and these are the nouns: a calendar, bars on a timeline, a
  // milestone, a person to do the work, a baseline to compare against.

  /// A month grid: the working-time editor.
  static void calendar(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(2.5, 3.5, 13.5, 13.5), stroke)
      ..drawLine(const Offset(2.5, 6.5), const Offset(13.5, 6.5), stroke)
      ..drawLine(const Offset(5.5, 2), const Offset(5.5, 5), stroke)
      ..drawLine(const Offset(10.5, 2), const Offset(10.5, 5), stroke);
  }

  /// Bars staggered across a timeline.
  static void envelope(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(2.5, 4, 13.5, 12), stroke)
      // The flap stops just inside the top edge rather than on it, so the two
      // strokes do not double up into a thick line at this size.
      ..drawPath(
        Path()
          ..moveTo(2.5, 4.6)
          ..lineTo(8, 8.6)
          ..lineTo(13.5, 4.6),
        stroke,
      );
  }

  static void person(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(8, 5.6), 2.4, stroke)
      ..drawPath(
        Path()
          ..moveTo(3.2, 13.5)
          ..cubicTo(3.2, 10.6, 5.3, 9.6, 8, 9.6)
          ..cubicTo(10.7, 9.6, 12.8, 10.6, 12.8, 13.5),
        stroke,
      );
  }

  static void reply(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(6.5, 3.5)
          ..lineTo(2.5, 7)
          ..lineTo(6.5, 10.5),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(2.5, 7)
          ..lineTo(9, 7)
          ..cubicTo(12.2, 7, 13.5, 9.2, 13.5, 13),
        stroke,
      );
  }

  static void send(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(14, 2.5)
          ..lineTo(2, 7.2)
          ..lineTo(7, 9)
          ..lineTo(8.8, 14)
          ..close(),
        stroke,
      )
      // The fold: what separates a paper plane from a triangle.
      ..drawLine(const Offset(7, 9), const Offset(14, 2.5), stroke);
  }

  static void flag(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(4, 2.5), const Offset(4, 13.5), stroke)
      ..drawPath(
        Path()
          ..moveTo(4, 3.5)
          ..lineTo(12.5, 3.5)
          ..lineTo(10.4, 6.5)
          ..lineTo(12.5, 9.5)
          ..lineTo(4, 9.5),
        stroke,
      );
  }

  static void gantt(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(3, 4.5), const Offset(10, 4.5), stroke)
      ..drawLine(const Offset(6, 8), const Offset(13, 8), stroke)
      ..drawLine(const Offset(3, 11.5), const Offset(9, 11.5), stroke);
  }

  /// The diamond a zero-duration task is drawn as.
  static void milestone(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(8, 2.8)
        ..lineTo(13.2, 8)
        ..lineTo(8, 13.2)
        ..lineTo(2.8, 8)
        ..close(),
      stroke,
    );
  }

  /// A person: the work resource.
  static void resource(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(8, 5.8), 2.6, stroke)
      ..drawPath(
        Path()
          ..moveTo(2.8, 13.4)
          ..quadraticBezierTo(8, 9.2, 13.2, 13.4),
        stroke,
      );
  }

  /// Two offset bars: the plan against the baseline it is measured from.
  static void baseline(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTWH(2.5, 3.8, 9, 3.4), stroke)
      ..drawRect(const Rect.fromLTWH(5, 8.8, 9, 3.4), stroke);
  }

  /// A triangle and a bang: something in the plan does not add up.
  static void warning(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(8, 2.6)
          ..lineTo(14.2, 13.4)
          ..lineTo(1.8, 13.4)
          ..close(),
        stroke,
      )
      ..drawLine(const Offset(8, 6.6), const Offset(8, 9.8), stroke)
      ..drawLine(const Offset(8, 11.4), const Offset(8, 11.7), stroke);
  }

  /// A sheet with a chart on it.
  static void report(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(3, 2.5, 13, 13.5), stroke)
      ..drawLine(const Offset(5.5, 10.8), const Offset(5.5, 8), stroke)
      ..drawLine(const Offset(8, 10.8), const Offset(8, 5.6), stroke)
      ..drawLine(const Offset(10.5, 10.8), const Offset(10.5, 7), stroke);
  }

  /// A cog: preferences.
  static void settings(Canvas canvas, Paint stroke) {
    canvas.drawCircle(const Offset(8, 8), 2.4, stroke);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final dx = math.cos(angle);
      final dy = math.sin(angle);
      canvas.drawLine(
        Offset(8 + dx * 4.1, 8 + dy * 4.1),
        Offset(8 + dx * 5.9, 8 + dy * 5.9),
        stroke,
      );
    }
  }

  /// Two chain links: the dependency between two tasks.
  static void link(Canvas canvas, Paint stroke) {
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2.2, 6, 7.2, 4),
          const Radius.circular(2),
        ),
        stroke,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(6.6, 6, 7.2, 4),
          const Radius.circular(2),
        ),
        stroke,
      );
  }

  /// A paperclip: attaching something to what is being written.
  ///
  /// Drawn as one open stroke rather than a closed shape — the gap at the
  /// bottom left is what reads as a clip rather than a bent tube, and it is the
  /// first thing to go when a paperclip is drawn too small to keep it.
  static void paperclip(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(14.09, 7.77)
        ..lineTo(7.97, 13.89)
        ..arcToPoint(const Offset(2.31, 8.23), radius: const Radius.circular(4))
        ..lineTo(8.43, 2.11)
        ..arcToPoint(
          const Offset(12.21, 5.88),
          radius: const Radius.circular(2.67),
        )
        ..lineTo(6.07, 12.01)
        ..arcToPoint(
          const Offset(4.19, 10.12),
          radius: const Radius.circular(1.33),
        )
        ..lineTo(9.85, 4.47),
      stroke,
    );
  }

  /// A funnel: narrowing a list to what matters.
  static void filter(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(2.5, 3.2)
        ..lineTo(13.5, 3.2)
        ..lineTo(9.2, 8.4)
        ..lineTo(9.2, 13.2)
        ..lineTo(6.8, 11.8)
        ..lineTo(6.8, 8.4)
        ..close(),
      stroke,
    );
  }

  /// Push a row one level deeper in an outline.
  static void indentIncrease(Canvas canvas, Paint stroke) {
    _indent(canvas, stroke, pointingRight: true);
  }

  /// Pull a row one level out of an outline.
  static void indentDecrease(Canvas canvas, Paint stroke) {
    _indent(canvas, stroke, pointingRight: false);
  }

  static void _indent(
    Canvas canvas,
    Paint stroke, {
    required bool pointingRight,
  }) {
    canvas
      ..drawLine(const Offset(2.5, 3.5), const Offset(13.5, 3.5), stroke)
      ..drawLine(const Offset(7, 8), const Offset(13.5, 8), stroke)
      ..drawLine(const Offset(2.5, 12.5), const Offset(13.5, 12.5), stroke)
      ..drawPath(
        pointingRight
            ? (Path()
                ..moveTo(2.5, 5.8)
                ..lineTo(4.9, 8)
                ..lineTo(2.5, 10.2))
            : (Path()
                ..moveTo(4.9, 5.8)
                ..lineTo(2.5, 8)
                ..lineTo(4.9, 10.2)),
        stroke,
      );
  }

  /// The longest path through a network, drawn as nodes on a run.
  static void criticalPath(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(4.2, 11.6), const Offset(7.6, 7.6), stroke)
      ..drawLine(const Offset(8.4, 6.8), const Offset(11.6, 4.4), stroke)
      ..drawCircle(const Offset(3.2, 12.5), 1.3, stroke)
      ..drawCircle(const Offset(8, 7.2), 1.3, stroke)
      ..drawCircle(const Offset(12.6, 3.6), 1.3, stroke);
  }

  // Media transport.

  /// Filled rather than stroked, and so is [pause].
  ///
  /// A transport control is read at a glance, often at the edge of vision while
  /// something else holds the attention, and a hairline triangle does not
  /// survive that. These two are the only glyphs in the set that carry weight
  /// on purpose.
  ///
  /// The triangle sits slightly right of the box's centre because a shape that
  /// points reads as centred when its area is, not when its bounds are.
  static void play(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(5.2, 3.4)
        ..lineTo(12.8, 8)
        ..lineTo(5.2, 12.6)
        ..close(),
      Paint()
        ..color = stroke.color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  static void pause(Canvas canvas, Paint stroke) {
    final fill = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(4.6, 3.6, 6.9, 12.4, const Radius.circular(0.6)),
        fill,
      )
      ..drawRRect(
        RRect.fromLTRBR(9.1, 3.6, 11.4, 12.4, const Radius.circular(0.6)),
        fill,
      );
  }

  /// A speaker with two waves. Pairs with [volumeOff].
  static void volume(Canvas canvas, Paint stroke) {
    _speaker(canvas, stroke);
    canvas
      ..drawArc(
        Rect.fromCircle(center: const Offset(8.4, 8), radius: 2.6),
        -math.pi / 3,
        2 * math.pi / 3,
        false,
        stroke,
      )
      ..drawArc(
        Rect.fromCircle(center: const Offset(8.4, 8), radius: 4.6),
        -math.pi / 3,
        2 * math.pi / 3,
        false,
        stroke,
      );
  }

  /// A speaker with the waves struck through — muted.
  ///
  /// A cross rather than a single slash: at 16 pixels a slash reads as one more
  /// wave, which is the opposite of the meaning.
  static void volumeOff(Canvas canvas, Paint stroke) {
    _speaker(canvas, stroke);
    canvas
      ..drawLine(const Offset(10.2, 6.2), const Offset(13.6, 9.8), stroke)
      ..drawLine(const Offset(13.6, 6.2), const Offset(10.2, 9.8), stroke);
  }

  /// The cone shared by [volume] and [volumeOff], so the two cannot drift.
  static void _speaker(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(3, 6.2)
        ..lineTo(5.2, 6.2)
        ..lineTo(8, 3.4)
        ..lineTo(8, 12.6)
        ..lineTo(5.2, 9.8)
        ..lineTo(3, 9.8)
        ..close(),
      stroke,
    );
  }

  // --- word processing ------------------------------------------------------

  /// An S with a rule through it. The rule carries the meaning, so it runs the
  /// full width while the letter stays narrow.
  static void strikethrough(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(10.8, 5.1)
          ..cubicTo(10.2, 3.6, 5.6, 3.2, 5.6, 6)
          ..cubicTo(5.6, 7.2, 7, 7.6, 8, 8)
          ..moveTo(8, 8)
          ..cubicTo(9.6, 8.5, 10.6, 9, 10.6, 10.2)
          ..cubicTo(10.6, 12.8, 6, 12.6, 5.2, 11.1),
        stroke,
      )
      ..drawLine(const Offset(2.8, 8), const Offset(13.2, 8), stroke);
  }

  /// Three numbered rows.
  ///
  /// The numerals are paths rather than type: a font at this size would not
  /// match the set's weight, and it would be the one glyph that changed shape
  /// when the ambient text style did. Each is kept inside a band 3 units tall
  /// centred on its own row — drawn any larger they touch, and three touching
  /// numerals read as one squiggle.
  static void numberedList(Canvas canvas, Paint stroke) {
    const rows = <double>[3.3, 8, 12.7];
    for (final y in rows) {
      canvas.drawLine(Offset(7.2, y), Offset(13.4, y), stroke);
    }

    // 1
    canvas
      ..drawLine(
        Offset(3.8, rows[0] - 1.25),
        Offset(3.8, rows[0] + 1.25),
        stroke,
      )
      ..drawLine(
        Offset(2.9, rows[0] - 0.7),
        Offset(3.8, rows[0] - 1.25),
        stroke,
      )
      // 2
      ..drawPath(
        Path()
          ..moveTo(2.7, rows[1] - 0.7)
          ..cubicTo(
            3.1,
            rows[1] - 1.75,
            5.1,
            rows[1] - 1.05,
            4.4,
            rows[1] - 0.1,
          )
          ..lineTo(2.7, rows[1] + 1.25)
          ..lineTo(4.9, rows[1] + 1.25),
        stroke,
      )
      // 3
      ..drawPath(
        Path()
          ..moveTo(2.8, rows[2] - 1.25)
          ..lineTo(4.9, rows[2] - 1.25)
          ..lineTo(3.7, rows[2] - 0.1)
          ..cubicTo(5.2, rows[2] - 0.1, 5, rows[2] + 1.45, 3.5, rows[2] + 1.2)
          ..cubicTo(
            3.2,
            rows[2] + 1.15,
            2.95,
            rows[2] + 1.05,
            2.8,
            rows[2] + 0.8,
          ),
        stroke,
      );
  }

  /// An outline: two top-level rows with an indented pair between them.
  static void multilevelList(Canvas canvas, Paint stroke) {
    final dot = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    const rows = <(double, double)>[
      (3.4, 3.4),
      (6.4, 6.5),
      (6.4, 9.5),
      (3.4, 12.6),
    ];
    for (final (left, y) in rows) {
      canvas
        ..drawCircle(Offset(left, y), 0.85, dot)
        ..drawLine(Offset(left + 2.4, y), Offset(13.2, y), stroke);
    }
  }

  /// Four full-width rows. Every line reaching both margins is what justified
  /// text looks like, and it is the only thing separating this from
  /// [alignLeft].
  static void alignJustify(Canvas canvas, Paint stroke) {
    for (var row = 0; row < 4; row++) {
      final y = 4.0 + row * 2.7;
      canvas.drawLine(Offset(3, y), Offset(13, y), stroke);
    }
  }

  /// A grid with a divided header row, because a plain grid at this size reads
  /// as a window.
  static void table(Canvas canvas, Paint stroke) {
    canvas
      ..drawRRect(
        RRect.fromLTRBR(2.5, 3, 13.5, 13, const Radius.circular(1)),
        stroke,
      )
      ..drawLine(const Offset(2.5, 6.3), const Offset(13.5, 6.3), stroke)
      ..drawLine(const Offset(2.5, 9.7), const Offset(13.5, 9.7), stroke)
      ..drawLine(const Offset(8, 6.3), const Offset(8, 13), stroke);
  }

  /// A frame with a horizon and a sun: the shape everyone reads as a picture.
  static void image(Canvas canvas, Paint stroke) {
    final fill = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(2.5, 3.5, 13.5, 12.5, const Radius.circular(1)),
        stroke,
      )
      ..drawCircle(const Offset(6, 6.6), 1.1, fill)
      ..drawPath(
        Path()
          ..moveTo(2.5, 11)
          ..lineTo(6.2, 8.4)
          ..lineTo(9, 10.3)
          ..lineTo(11.2, 8.6)
          ..lineTo(13.5, 10.4),
        stroke,
      );
  }

  /// An object with a named line under it: the caption on a figure.
  ///
  /// **The object is filled, not framed, and that is what keeps it off
  /// [image].** Drawn as an outlined frame — which is Word's shape and the
  /// first thing tried — it is [image] with the sun and the mountains taken
  /// out, and at fifteen pixels [image]'s interior is only a few marks anyway.
  /// A solid slab against a light frame with specks in it is a difference that
  /// survives; an empty frame against a nearly empty frame is not.
  ///
  /// Two rules rather than one, the second short: that is a paragraph, and a
  /// paragraph under a thing is a caption. One rule reads as a rule, and a
  /// single short centred one reads as a pedestal — which is how the outlined
  /// versions came out looking like `monitor`.
  ///
  /// **The gap does the rest of the work.** With the first rule two units under
  /// the slab the two merge into one mass with a thick base; at nearly three
  /// they separate and the caption reads as something attached to the object
  /// rather than part of it.
  ///
  /// Not `stepBadge`, which is `paint`'s numeral stamp and says *a number*.
  /// What a caption is for is that the object has a label; the number in it
  /// keeps itself.
  static void caption(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(
        const Rect.fromLTRB(2.6, 2.6, 13.4, 8.4),
        Paint()
          ..color = stroke.color
          ..isAntiAlias = true,
      )
      ..drawLine(const Offset(2.6, 11.2), const Offset(13.4, 11.2), stroke)
      ..drawLine(const Offset(2.6, 13.4), const Offset(8.6, 13.4), stroke);
  }

  /// Text, air, a dashed rule, air, then text.
  ///
  /// The air matters: with the rows evenly spaced the dashed line reads as one
  /// more row of text rather than as the break between two pages.
  static void pageBreak(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(3, 2.3), const Offset(13, 2.3), stroke)
      ..drawLine(const Offset(3, 4.5), const Offset(10, 4.5), stroke)
      ..drawLine(const Offset(3, 11.5), const Offset(13, 11.5), stroke)
      ..drawLine(const Offset(3, 13.7), const Offset(10, 13.7), stroke);
    for (final x in const <double>[2.4, 6.6, 10.8]) {
      canvas.drawLine(Offset(x, 8), Offset(x + 2.8, 8), stroke);
    }
  }

  // Page furniture: what a word processor's Insert, Layout and View tabs put
  // *on the page* rather than into the text.
  //
  // Two sheet proportions, not one, and the reason is legibility rather than
  // taste. [header] and [footer] want a narrow portrait sheet, because on a
  // wide one a band across the top is [splitWindow] with its splitter moved.
  // [margins] and [pageWidth] want a wide one, because what has to be seen on
  // them — an even white border, an arrow with two heads — is two pixels
  // across on a narrow sheet and a smudge. Where two glyphs do share a sheet
  // they share it exactly, which is what lets the mark be the thing the eye
  // reads.

  /// A page with a band across the top, and [footer] with the same band across
  /// the bottom.
  ///
  /// An exact mirror about the middle of the sheet, on purpose. The two
  /// commands differ in one thing — which end of the page the running text sits
  /// at — and a pair of glyphs that differed in several would leave the reader
  /// comparing details instead of seeing the answer.
  ///
  /// The band is filled, full-width and twice a stroke thick. Drawn at the
  /// weight of the body lines and inset from the page edges the way they are,
  /// it is a third rule rather than a band: at fifteen pixels the first
  /// attempt read as a page with three stripes on it either way up, and the
  /// mirror was invisible. Solid against thin survives; thick against thin does
  /// not.
  static void header(Canvas canvas, Paint stroke) =>
      _runningText(canvas, stroke, atTop: true);

  /// A page with a band across the bottom. The mirror of [header].
  static void footer(Canvas canvas, Paint stroke) =>
      _runningText(canvas, stroke, atTop: false);

  static void _runningText(Canvas canvas, Paint stroke, {required bool atTop}) {
    canvas
      ..drawRect(const Rect.fromLTRB(4, 2.5, 12, 13.5), stroke)
      ..drawRect(
        atTop
            ? const Rect.fromLTRB(4, 2.5, 12, 5.6)
            : const Rect.fromLTRB(4, 10.4, 12, 13.5),
        Paint()
          ..color = stroke.color
          ..isAntiAlias = true,
      );
    for (final y
        in atTop ? const <double>[8.4, 11.2] : const <double>[7.6, 4.8]) {
      canvas.drawLine(Offset(5.6, y), Offset(10.4, y), stroke);
    }
  }

  /// A hash, filling the grid: the mark for a number.
  ///
  /// No sheet behind it, which was the first thing tried and the thing that
  /// failed. A page leaves about seven pixels of interior at working size, and
  /// a hash inside that is four strokes with sub-pixel gaps — it renders as a
  /// dark square. Put outside the sheet it is a smear beside a box. The hash
  /// needs the whole grid, and having it, it is crisp.
  ///
  /// A hash rather than a numeral for the same reason [stepBadge]'s comment
  /// gives, and for one more: whichever digit were drawn would be a claim about
  /// where a document's numbering starts.
  static void pageNumber(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(6.9, 2.8), const Offset(5.5, 13.2), stroke)
      ..drawLine(const Offset(11.1, 2.8), const Offset(9.7, 13.2), stroke)
      ..drawLine(const Offset(3.2, 6.2), const Offset(13.2, 6.2), stroke)
      ..drawLine(const Offset(2.8, 9.8), const Offset(12.8, 9.8), stroke);
  }

  /// A sheet with the text block filled, so the margin is the white round it.
  ///
  /// The dashed inner rectangle Word draws is not available at this size: a
  /// dash and its gap together come to about a pixel, so the rule renders
  /// solid, and the glyph is then two concentric rectangles a pixel and a half
  /// apart — a smudge. Filling the block inverts the problem and gives the
  /// margin the room instead.
  ///
  /// On a wide sheet rather than a portrait one, and the inset is equal on all
  /// four sides. A portrait sheet leaves under two pixels at the left and right
  /// and the block fuses with the frame down both edges, which is a page with a
  /// picture on it. Even white all the way round is the whole message.
  static void margins(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(2.6, 2.5, 13.4, 13.5), stroke)
      ..drawRect(
        const Rect.fromLTRB(5.2, 5.1, 10.8, 10.9),
        Paint()
          ..color = stroke.color
          ..isAntiAlias = true,
      );
  }

  /// A page and the arrow that turns it.
  ///
  /// Not two pages side by side, one portrait and one landscape: at fifteen
  /// pixels each sheet is under five pixels across and the difference between
  /// the two proportions is a pixel. One sheet the reader can see is portrait,
  /// with the turn shown rather than its result.
  static void orientation(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(2.6, 5.6, 9.2, 13.6), stroke)
      ..drawPath(
        Path()
          ..moveTo(4.6, 4.2)
          ..cubicTo(7.6, 1.2, 12.2, 2, 13.4, 5.6),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(11, 5.4)
          ..lineTo(13.6, 6.2)
          ..lineTo(14.2, 3.4),
        stroke,
      );
  }

  /// A sheet measured across: a double-headed arrow inside it.
  ///
  /// Deliberately not two arrows head to tail — that is [swap], and swap means
  /// exchange. One shaft with a head at each end is a measurement, which is
  /// what fitting the width is.
  ///
  /// Inside the page, on the wide sheet [margins] uses. Run outside the sheet
  /// the two shafts are under four pixels each and the glyph reads as a plus;
  /// drawn inside a narrow one the heads close up against the shaft into a bar.
  static void pageWidth(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(2.6, 2.5, 13.4, 13.5), stroke)
      ..drawLine(const Offset(4.4, 8), const Offset(11.6, 8), stroke)
      ..drawPath(
        Path()
          ..moveTo(6.4, 6.1)
          ..lineTo(4.4, 8)
          ..lineTo(6.4, 9.9),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(9.6, 6.1)
          ..lineTo(11.6, 8)
          ..lineTo(9.6, 9.9),
        stroke,
      );
  }

  /// A pennant with a notch cut out of its foot.
  ///
  /// The notch is what separates it from [flag], which is a pole with a banner
  /// on the top half. A bookmark is the whole shape and hangs from the top of
  /// the box; a flag is off to one side of a line. At fifteen pixels the two
  /// silhouettes have nothing in common, which is the point of not drawing this
  /// as a flag with a different tail.
  static void bookmark(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(4.5, 2.6)
        ..lineTo(11.5, 2.6)
        ..lineTo(11.5, 13.4)
        ..lineTo(8, 10.1)
        ..lineTo(4.5, 13.4)
        ..close(),
      stroke,
    );
  }

  /// An arrow going *into* a page, through a break in its edge: a reference to
  /// somewhere else in this document.
  ///
  /// The break is the glyph. An arrow that stops outside the sheet points *at*
  /// a document; one that passes through the edge goes into it, which is what a
  /// cross-reference does — and the two were drawn side by side before this one
  /// was chosen.
  ///
  /// It has to differ from its neighbours by more than the position of a mark:
  /// it sits beside [link] and [bookmark], a row under [header] and [footer],
  /// and near [margins] and [pageWidth], so a page with something small on it
  /// was already several glyphs in the same band. Breaking the outline changes
  /// the silhouette rather than the contents, which is what none of those do.
  ///
  /// Rejected on the sheet, all at fifteen pixels: the arrow crossing an
  /// unbroken edge (the head lands on the outline and the two smear together),
  /// lines of text on the page (they close into a block and it becomes [header]
  /// with an arrow), a filled bar inside marking the target (it lines up with
  /// the shaft and reads as one stroke straight through the page), and two
  /// pages with an arrow between them (each sheet is under five pixels wide and
  /// the pair reads as merging cells).
  static void crossReference(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        // The sheet, left open where the arrow goes through.
        Path()
          ..moveTo(6.6, 6.2)
          ..lineTo(6.6, 2.6)
          ..lineTo(13.4, 2.6)
          ..lineTo(13.4, 13.4)
          ..lineTo(6.6, 13.4)
          ..lineTo(6.6, 9.8),
        stroke,
      )
      ..drawLine(const Offset(1.4, 8), const Offset(10.4, 8), stroke)
      ..drawPath(
        Path()
          ..moveTo(8, 5.6)
          ..lineTo(10.4, 8)
          ..lineTo(8, 10.4),
        stroke,
      );
  }

  /// An omega, which is what Word's Symbol button shows.
  ///
  /// Deliberately not [sigma]: a capital sigma means *sum*, and it already
  /// stands for AutoSum in this kit. A button that inserts an arbitrary
  /// character cannot be the same picture as one that adds numbers up.
  static void symbol(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(3.4, 12.9)
        ..lineTo(6.4, 12.9)
        ..cubicTo(4.3, 11.5, 3.3, 9.8, 3.3, 8)
        ..cubicTo(3.3, 5.2, 5.4, 3.1, 8, 3.1)
        ..cubicTo(10.6, 3.1, 12.7, 5.2, 12.7, 8)
        ..cubicTo(12.7, 9.8, 11.7, 11.5, 9.6, 12.9)
        ..lineTo(12.6, 12.9),
      stroke,
    );
  }

  /// An A over a bar. The bar is where the current colour goes, so a caller can
  /// paint a swatch beneath the glyph rather than recolouring the letter.
  static void fontColor(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(3.6, 10.2)
          ..lineTo(7.4, 2.8)
          ..lineTo(11.2, 10.2),
        stroke,
      )
      ..drawLine(const Offset(5.1, 7.4), const Offset(9.7, 7.4), stroke)
      ..drawLine(const Offset(3, 13.2), const Offset(13, 13.2), stroke);
  }

  /// A capital and a lowercase of the same letter: change case.
  ///
  /// The pair is the meaning. One letter says "text"; two sizes of the *same*
  /// letter say "the case of it", which is why the small one has to stay
  /// readable as an `a` rather than becoming a blob beside the `A`.
  ///
  /// **The crossbar sits lower than a letterform would put it** -- three
  /// quarters of the way down rather than [fontColor]'s three fifths. That is
  /// forced by the pixel grid, not chosen: at fifteen pixels the counter above
  /// the bar is about four pixels by two, and drawn at the correct height it
  /// closes into a solid triangle and the A stops being an A. The version with
  /// the letterform-correct bar was rendered and rejected on exactly that.
  ///
  /// The `A` is also narrower than [fontColor]'s, which has the whole box to
  /// itself. Sharing the box with an `a` is what pays for the second letter.
  static void changeCase(Canvas canvas, Paint stroke) {
    canvas
      // The capital.
      ..drawPath(
        Path()
          ..moveTo(1.2, 11.8)
          ..lineTo(4.4, 2)
          ..lineTo(7.6, 11.8),
        stroke,
      )
      ..drawLine(const Offset(2, 9.4), const Offset(6.8, 9.4), stroke)
      // The lowercase: a closed bowl and a stem down its right side.
      ..drawCircle(const Offset(11.5, 9.2), 2.5, stroke)
      ..drawLine(const Offset(14, 6.7), const Offset(14, 11.8), stroke);
  }

  /// An A with a cross beside it: strip what was applied and leave the letter.
  ///
  /// A cross rather than an eraser — a rubber drawn at sixteen pixels is an
  /// indistinct blob, and the cross is already this set's mark for "not this".
  static void clearFormat(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(1.8, 11.4)
          ..lineTo(5.4, 3.4)
          ..lineTo(9, 11.4),
        stroke,
      )
      ..drawLine(const Offset(3.2, 8.4), const Offset(7.6, 8.4), stroke)
      ..drawLine(const Offset(10.2, 8.2), const Offset(14, 12), stroke)
      ..drawLine(const Offset(14, 8.2), const Offset(10.2, 12), stroke);
  }

  /// A marker pen above the band it leaves. Same arrangement as [fontColor], so
  /// the two sit together in a bar without either looking taller.
  static void highlight(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(4.4, 9.6)
          ..lineTo(9.8, 3.2)
          ..lineTo(12.4, 5.4)
          ..lineTo(7, 11.8)
          ..lineTo(4.4, 11.8)
          ..close(),
        stroke,
      )
      ..drawLine(const Offset(4.4, 8.2), const Offset(7, 10.4), stroke)
      ..drawLine(const Offset(3, 13.4), const Offset(13, 13.4), stroke);
  }

  /// A speech bubble with a tail, and two lines of what was said.
  static void comment(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(3.5, 3)
          ..lineTo(12.5, 3)
          ..cubicTo(13.3, 3, 13.5, 3.5, 13.5, 4)
          ..lineTo(13.5, 9.5)
          ..cubicTo(13.5, 10.2, 13.1, 10.5, 12.5, 10.5)
          ..lineTo(7, 10.5)
          ..lineTo(4.2, 13.2)
          ..lineTo(4.2, 10.5)
          ..lineTo(3.5, 10.5)
          ..cubicTo(2.9, 10.5, 2.5, 10.2, 2.5, 9.5)
          ..lineTo(2.5, 4)
          ..cubicTo(2.5, 3.4, 2.9, 3, 3.5, 3)
          ..close(),
        stroke,
      )
      ..drawLine(const Offset(5, 5.8), const Offset(11, 5.8), stroke)
      ..drawLine(const Offset(5, 8), const Offset(9, 8), stroke);
  }

  /// A change bar in the margin beside text, with an insertion caret.
  ///
  /// The bar down the margin is the convention every word processor prints for
  /// a revised paragraph, and it is what makes this glyph mean *recorded*
  /// rather than merely *edited*. Deliberately not a pen over a rule — that is
  /// [highlight], and at sixteen pixels the two were the same picture.
  static void trackChanges(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(2.4, 2.8), const Offset(2.4, 13.2), stroke)
      ..drawLine(const Offset(5.2, 3.8), const Offset(13.4, 3.8), stroke)
      ..drawLine(const Offset(5.2, 7.4), const Offset(10.6, 7.4), stroke)
      ..drawLine(const Offset(5.2, 12.8), const Offset(13.4, 12.8), stroke)
      ..drawPath(
        Path()
          ..moveTo(8.2, 11)
          ..lineTo(9.8, 9)
          ..lineTo(11.4, 11),
        stroke,
      );
  }

  /// A magnifier over a rule: find, then act on what was found.
  static void findReplace(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(7, 6.4), 3.6, stroke)
      ..drawLine(const Offset(9.7, 9.1), const Offset(12.6, 12), stroke)
      ..drawLine(const Offset(2.6, 13.4), const Offset(13.4, 13.4), stroke);
  }

  /// Rows of text with a double-headed arrow measuring the gap beside them.
  static void lineSpacing(Canvas canvas, Paint stroke) {
    for (final y in const <double>[3.6, 7.2, 10.8, 13.4]) {
      canvas.drawLine(Offset(6.6, y), Offset(13.4, y), stroke);
    }
    canvas.drawPath(
      Path()
        ..moveTo(3.6, 3)
        ..lineTo(3.6, 13.6)
        ..moveTo(2.2, 4.6)
        ..lineTo(3.6, 3)
        ..lineTo(5, 4.6)
        ..moveTo(2.2, 12)
        ..lineTo(3.6, 13.6)
        ..lineTo(5, 12),
      stroke,
    );
  }

  /// An x with a raised 2.
  static void superscript(Canvas canvas, Paint stroke) =>
      _script(canvas, stroke, raised: true);

  /// An x with a dropped 2.
  static void subscript(Canvas canvas, Paint stroke) =>
      _script(canvas, stroke, raised: false);

  /// The x and the 2 shared by [superscript] and [subscript]. Only the height
  /// of the 2 differs, which is exactly the distinction being drawn — so the
  /// two glyphs cannot drift apart in anything else.
  static void _script(Canvas canvas, Paint stroke, {required bool raised}) {
    final top = raised ? 2.6 : 8.6;
    canvas
      ..drawLine(const Offset(2.6, 4.4), const Offset(9, 12.2), stroke)
      ..drawLine(const Offset(9, 4.4), const Offset(2.6, 12.2), stroke)
      ..drawPath(
        Path()
          ..moveTo(10.6, top + 0.8)
          ..cubicTo(11.2, top - 0.2, 13.4, top + 0.6, 12.4, top + 1.9)
          ..lineTo(10.6, top + 3.6)
          ..lineTo(13.4, top + 3.6),
        stroke,
      );
  }

  /// A roller, its handle, and the band it lays down.
  ///
  /// A brush was tried first and read as a bottle: at this size the taper of
  /// bristles is a few pixels and carries no meaning. A roller is all
  /// rectangles, which survive being small.
  static void paintFormat(Canvas canvas, Paint stroke) {
    canvas
      ..drawRRect(
        RRect.fromLTRBR(2.4, 2.6, 11, 6.2, const Radius.circular(0.8)),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(11, 4.4)
          ..lineTo(12.9, 4.4)
          ..lineTo(12.9, 8.6)
          ..lineTo(7.6, 8.6)
          ..lineTo(7.6, 9.8),
        stroke,
      )
      ..drawRRect(
        RRect.fromLTRBR(5.6, 9.8, 9.6, 13.6, const Radius.circular(0.8)),
        stroke,
      );
  }

  /// A capital H. The letter is the convention for a heading level, and a
  /// caller wanting "H1" draws the numeral beside it rather than in it.
  static void heading(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(3.4, 3), const Offset(3.4, 13), stroke)
      ..drawLine(const Offset(10.4, 3), const Offset(10.4, 13), stroke)
      ..drawLine(const Offset(3.4, 8), const Offset(10.4, 8), stroke);
  }

  /// The pilcrow, U+00B6 — drawn rather than typed, so it matches the set's
  /// weight instead of whatever font happens to be in the row.
  static void pilcrow(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(9.4, 3)
          ..lineTo(6.2, 3)
          ..cubicTo(3.2, 3, 3.2, 8.6, 6.2, 8.6)
          ..lineTo(9.4, 8.6),
        stroke,
      )
      ..drawLine(const Offset(9.4, 3), const Offset(9.4, 13), stroke)
      ..drawLine(const Offset(12.4, 3), const Offset(12.4, 13), stroke)
      ..drawLine(const Offset(9.4, 3), const Offset(12.8, 3), stroke);
  }

  /// A rule with graduated ticks, long alternating with short.
  static void ruler(Canvas canvas, Paint stroke) {
    canvas.drawRRect(
      RRect.fromLTRBR(2, 5.5, 14, 10.5, const Radius.circular(1)),
      stroke,
    );
    for (var i = 1; i <= 5; i++) {
      final x = 2 + i * 2.0;
      canvas.drawLine(Offset(x, 5.5), Offset(x, i.isEven ? 7.4 : 8.4), stroke);
    }
  }

  // Capture and annotation.

  /// The pointer, for the tool that selects and moves rather than draws.
  static void cursor(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(4.6, 2.4)
        ..lineTo(4.6, 12.4)
        ..lineTo(7.1, 9.9)
        ..lineTo(8.9, 13.4)
        ..lineTo(10.6, 12.6)
        ..lineTo(8.9, 9.2)
        ..lineTo(12.2, 8.9)
        ..close(),
      stroke,
    );
  }

  /// The marquee: four corner brackets rather than a closed rectangle, so it
  /// reads as a region being chosen and not as a rectangle being drawn — which
  /// is what [rectangle] is for, and the two sit next to each other in a tool
  /// strip.
  static void regionSelect(Canvas canvas, Paint stroke) {
    const inset = 2.5;
    const arm = 3.0;
    const far = SlateIcons.grid - inset;
    canvas
      ..drawPath(
        Path()
          ..moveTo(inset, inset + arm)
          ..lineTo(inset, inset)
          ..lineTo(inset + arm, inset),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(far - arm, inset)
          ..lineTo(far, inset)
          ..lineTo(far, inset + arm),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(far, far - arm)
          ..lineTo(far, far)
          ..lineTo(far - arm, far),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(inset + arm, far)
          ..lineTo(inset, far)
          ..lineTo(inset, far - arm),
        stroke,
      );
  }

  /// A display, for capturing one whole screen.
  static void monitor(Canvas canvas, Paint stroke) {
    canvas
      ..drawRRect(
        RRect.fromLTRBR(1.8, 3, 14.2, 11.4, const Radius.circular(1.4)),
        stroke,
      )
      ..drawLine(const Offset(8, 11.4), const Offset(8, 13.4), stroke)
      ..drawLine(const Offset(5.6, 13.4), const Offset(10.4, 13.4), stroke);
  }

  /// A camera, for taking the shot.
  static void camera(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(5.8, 4.4)
          ..lineTo(6.7, 2.6)
          ..lineTo(9.3, 2.6)
          ..lineTo(10.2, 4.4),
        stroke,
      )
      ..drawRRect(
        RRect.fromLTRBR(1.8, 4.4, 14.2, 13.4, const Radius.circular(1.6)),
        stroke,
      )
      ..drawCircle(const Offset(8, 8.9), 2.6, stroke);
  }

  /// A stopwatch, for a delayed capture.
  static void timer(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(8, 9.4), 4.6, stroke)
      ..drawLine(const Offset(8, 4.8), const Offset(8, 2.8), stroke)
      ..drawLine(const Offset(6.2, 2.8), const Offset(9.8, 2.8), stroke)
      ..drawLine(const Offset(8, 9.4), const Offset(8, 6.4), stroke);
  }

  /// Two corner marks, the way a photographic crop has always been shown.
  static void crop(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(4.6, 1.8)
          ..lineTo(4.6, 11.4)
          ..lineTo(14.2, 11.4),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(1.8, 4.6)
          ..lineTo(11.4, 4.6)
          ..lineTo(11.4, 14.2),
        stroke,
      );
  }

  static void rectangle(Canvas canvas, Paint stroke) {
    canvas.drawRRect(
      RRect.fromLTRBR(2.4, 4, 13.6, 12, const Radius.circular(1)),
      stroke,
    );
  }

  static void ellipse(Canvas canvas, Paint stroke) {
    canvas.drawOval(const Rect.fromLTRB(2.4, 4, 13.6, 12), stroke);
  }

  static void line(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(2.8, 13.2), const Offset(13.2, 2.8), stroke);
  }

  /// A diagonal arrow — the annotation kind. The existing [arrowLeft] and
  /// [arrowRight] are horizontal and belong to navigation; an arrow tool that
  /// only ever pointed sideways would be a strange thing to offer.
  static void arrow(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(2.8, 13.2), const Offset(13.2, 2.8), stroke)
      ..drawPath(
        Path()
          ..moveTo(8.2, 2.8)
          ..lineTo(13.2, 2.8)
          ..lineTo(13.2, 7.8),
        stroke,
      );
  }

  /// A droplet: the mark every image editor uses for a blur.
  static void blur(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(8, 2.4)
        ..cubicTo(8, 2.4, 3.4, 7.8, 3.4, 10.1)
        ..cubicTo(3.4, 12.7, 5.5, 13.9, 8, 13.9)
        ..cubicTo(10.5, 13.9, 12.6, 12.7, 12.6, 10.1)
        ..cubicTo(12.6, 7.8, 8, 2.4, 8, 2.4)
        ..close(),
      stroke,
    );
  }

  /// A mosaic. The cells are filled in a checker rather than left as a bare
  /// grid, which is what keeps it from reading as [table].
  static void pixelate(Canvas canvas, Paint stroke) {
    const origin = 2.6;
    const cell = 3.6;
    final fill = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    for (var row = 0; row < 3; row++) {
      for (var column = 0; column < 3; column++) {
        if ((row + column).isOdd) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            origin + column * cell,
            origin + row * cell,
            cell,
            cell,
          ),
          fill,
        );
      }
    }
    canvas.drawRect(Rect.fromLTWH(origin, origin, cell * 3, cell * 3), stroke);
  }

  /// A numbered step marker: a filled disc with the numeral knocked out of it.
  ///
  /// Drawn solid rather than as a ring with a digit inside, for two reasons.
  /// [info] is already a ring with a vertical stroke through it, and at fifteen
  /// pixels a ringed "1" is the same picture. And a filled disc with a white
  /// numeral is what the tool actually stamps on an image, so the glyph is the
  /// mark rather than a description of it. Negative space survives being small
  /// where a third thin stroke inside a ring does not.
  static void stepBadge(Canvas canvas, Paint stroke) {
    final numeral = Path()
      ..addRect(const Rect.fromLTRB(7.2, 4.4, 8.9, 11.6))
      ..addRect(const Rect.fromLTRB(5.6, 10.2, 10.5, 11.6))
      ..addPath(
        Path()
          ..moveTo(7.2, 4.4)
          ..lineTo(7.2, 7.1)
          ..lineTo(5.5, 6.4)
          ..close(),
        Offset.zero,
      );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(8, 8), radius: 6.4)),
        numeral,
      ),
      Paint()
        ..color = stroke.color
        ..isAntiAlias = true,
    );
  }

  // Spreadsheet. A grid is the noun almost all of these are built from, and the
  // ones that are not -- the number formats, the sigma, the fx -- are the marks
  // a spreadsheet already prints in its own cells.

  /// A clipboard with a page laid over it.
  static void paste(Canvas canvas, Paint stroke) {
    canvas
      ..drawRRect(
        RRect.fromLTRBR(2.5, 3.4, 10.4, 13.5, const Radius.circular(1)),
        stroke,
      )
      ..drawRRect(
        RRect.fromLTRBR(4.6, 1.9, 8.3, 4.4, const Radius.circular(0.8)),
        stroke,
      )
      ..drawRRect(
        RRect.fromLTRBR(7.6, 7.4, 13.5, 13.5, const Radius.circular(1)),
        Paint()
          ..color = stroke.color
          ..style = PaintingStyle.fill,
      );
  }

  /// Scissors: two blades crossed over two finger holes.
  static void cut(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(4.6, 2.4), const Offset(10.4, 10.6), stroke)
      ..drawLine(const Offset(11.4, 2.4), const Offset(5.6, 10.6), stroke)
      ..drawCircle(const Offset(4.6, 12.2), 1.7, stroke)
      ..drawCircle(const Offset(11.4, 12.2), 1.7, stroke);
  }

  // Borders, as a family of three. The picture is the same four cells every
  // time and only the weight of each edge changes, because that is the one
  // thing the button is about: solid where the border lands, dashed where it
  // does not. Drawn as three separate glyphs rather than one with a flag so a
  // toolbar can put all three in a popover side by side.

  /// Every edge of a two-by-two block.
  static void borders(Canvas canvas, Paint stroke) {
    _borderGrid(canvas, stroke, outline: true, inner: true);
  }

  /// The outside of the block, with the inner cross left off.
  static void bordersOutline(Canvas canvas, Paint stroke) {
    _borderGrid(canvas, stroke, outline: true, inner: false);
  }

  /// No edge at all -- the whole grid dashed.
  static void bordersNone(Canvas canvas, Paint stroke) {
    _borderGrid(canvas, stroke, outline: false, inner: false);
  }

  static void _borderGrid(
    Canvas canvas,
    Paint stroke, {
    required bool outline,
    required bool inner,
  }) {
    const a = 2.6;
    const b = 13.4;
    const mid = 8.0;
    void edge(Offset from, Offset to, {required bool solid}) {
      if (solid) {
        canvas.drawLine(from, to, stroke);
      } else {
        _dashed(canvas, stroke, from, to);
      }
    }

    edge(const Offset(a, a), const Offset(b, a), solid: outline);
    edge(const Offset(a, b), const Offset(b, b), solid: outline);
    edge(const Offset(a, a), const Offset(a, b), solid: outline);
    edge(const Offset(b, a), const Offset(b, b), solid: outline);
    edge(const Offset(a, mid), const Offset(b, mid), solid: inner);
    edge(const Offset(mid, a), const Offset(mid, b), solid: inner);
  }

  /// A dashed run between two points, on the axis they differ in.
  static void _dashed(Canvas canvas, Paint stroke, Offset from, Offset to) {
    // The gap has to beat the stroke weight or the dashes bleed into each
    // other and the run reads solid -- which is the whole distinction these
    // three glyphs are built on.
    const dash = 1.4;
    const gap = 2.1;
    final total = (to - from).distance;
    if (total <= 0) return;
    final step = (to - from) / total;
    for (var at = 0.0; at < total; at += dash + gap) {
      final end = math.min(at + dash, total);
      canvas.drawLine(from + step * at, from + step * end, stroke);
    }
  }

  /// A cell filling up, over a bar.
  ///
  /// The bar is where the current colour goes, the same arrangement
  /// [fontColor] uses, so the two sit side by side on a toolbar and a caller
  /// paints one swatch under either.
  ///
  /// A cell half full rather than a tipped bucket. The bucket is what Excel
  /// draws, and at sixteen pixels it is an indistinct lump with a line coming
  /// out of it -- tested, and it read as an eraser. What the button does is put
  /// colour *in a cell*, and a cell with colour rising in it says that without
  /// needing the reader to recognise a container at eight pixels across.
  static void fillColor(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(const Rect.fromLTRB(3.4, 2.4, 12.6, 11), stroke)
      ..drawRect(
        const Rect.fromLTRB(3.4, 7, 12.6, 11),
        Paint()
          ..color = stroke.color
          ..style = PaintingStyle.fill,
      )
      ..drawLine(const Offset(3, 13.4), const Offset(13, 13.4), stroke);
  }

  // Vertical alignment. A rule at the edge the text is pushed against, and the
  // lines of text packed against it -- so the three differ in the one way the
  // control differs, and none of them needs a letterform.
  //
  // `cellAlign*` rather than `alignTop`, because [alignLeft], [alignCenter] and
  // [alignRight] already own "align text" in this kit and mean the other axis:
  // a bare `alignTop` sitting beside them reads as the fourth member of that
  // family rather than as a different question. Both applications that want
  // these mean the content inside a cell -- a spreadsheet's, and a word
  // processor's table -- so the name says cell.

  /// Text against the top of its cell.
  static void cellAlignTop(Canvas canvas, Paint stroke) {
    _verticalAlign(
      canvas,
      stroke,
      rule: 2.8,
      lines: const <double>[5.6, 8, 10.4],
    );
  }

  /// Text centred between the top and the bottom.
  static void cellAlignMiddle(Canvas canvas, Paint stroke) {
    _verticalAlign(canvas, stroke, rule: 8, lines: const <double>[4.4, 11.6]);
  }

  /// Text against the bottom of its cell.
  static void cellAlignBottom(Canvas canvas, Paint stroke) {
    _verticalAlign(
      canvas,
      stroke,
      rule: 13.2,
      lines: const <double>[5.6, 8, 10.4],
    );
  }

  static void _verticalAlign(
    Canvas canvas,
    Paint stroke, {
    required double rule,
    required List<double> lines,
  }) {
    canvas.drawLine(Offset(2.5, rule), Offset(13.5, rule), stroke);
    for (final y in lines) {
      canvas.drawLine(Offset(4.2, y), Offset(11.8, y), stroke);
    }
  }

  /// A line of text that runs out of room and turns back under itself.
  static void wrapText(Canvas canvas, Paint stroke) {
    canvas
      ..drawLine(const Offset(2.5, 3.4), const Offset(13.5, 3.4), stroke)
      ..drawPath(
        Path()
          ..moveTo(2.5, 8)
          ..lineTo(11, 8)
          ..cubicTo(13.4, 8, 13.4, 12, 11, 12)
          ..lineTo(6.4, 12),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(8.4, 10)
          ..lineTo(6.4, 12)
          ..lineTo(8.4, 14),
        stroke,
      );
  }

  // Merge, as a pair. The seam is the whole story: dashed once the two cells
  // are one, solid while they are still two, with the arrows saying which way
  // the press moves them.

  /// Two cells becoming one: arrows inward, and no seam at all.
  ///
  /// The dashed seam this used to carry was one mark too many. Three things
  /// competing for the middle four units -- two arrowheads and a dotted line --
  /// closed into a single dark patch at working size. The arrows already say
  /// "bring these together"; the absent seam is the result, and drawing the
  /// result as well as the action is what made it unreadable.
  static void mergeCells(Canvas canvas, Paint stroke) {
    _mergeFrame(canvas, stroke, seamSolid: false, seamDrawn: false);
    _mergeArrows(canvas, stroke, outward: false);
  }

  /// One cell becoming two: arrows outward, the seam drawn back in.
  static void unmergeCells(Canvas canvas, Paint stroke) {
    _mergeFrame(canvas, stroke, seamSolid: true, seamDrawn: true);
    _mergeArrows(canvas, stroke, outward: true);
  }

  static void _mergeFrame(
    Canvas canvas,
    Paint stroke, {
    required bool seamSolid,
    required bool seamDrawn,
  }) {
    canvas.drawRect(const Rect.fromLTRB(2.6, 4.2, 13.4, 11.8), stroke);
    if (!seamDrawn) return;
    if (seamSolid) {
      canvas.drawLine(const Offset(8, 4.2), const Offset(8, 11.8), stroke);
    } else {
      _dashed(canvas, stroke, const Offset(8, 4.2), const Offset(8, 11.8));
    }
  }

  static void _mergeArrows(
    Canvas canvas,
    Paint stroke, {
    required bool outward,
  }) {
    // Tail to head, so the arrowhead is always at the end that moves. The
    // inward pair stops at 6.2 rather than 6.6: two arrowheads 1.4 units apart
    // read as one diamond in the middle of the box.
    final double leftTail = outward ? 6.2 : 3.4;
    final double leftHead = outward ? 3.4 : 6.2;
    canvas
      ..drawLine(Offset(leftTail, 8), Offset(leftHead, 8), stroke)
      ..drawLine(Offset(16 - leftTail, 8), Offset(16 - leftHead, 8), stroke);
    for (final (tail, head) in <(double, double)>[
      (leftTail, leftHead),
      (16 - leftTail, 16 - leftHead),
    ]) {
      // Behind the tip along the direction of travel. Deriving this from which
      // half of the box the tip sat in instead drew both heads inside out on
      // the inward pair, which is what the diamond in the middle was.
      final double back = head + (head > tail ? -1.6 : 1.6);
      canvas.drawPath(
        Path()
          ..moveTo(back, 6.4)
          ..lineTo(head, 8)
          ..lineTo(back, 9.6),
        stroke,
      );
    }
  }

  // Number formats. Excel's own marks, and deliberately so: a percent button
  // that does not show a percent sign is a button nobody finds twice.

  /// The percent sign.
  static void percent(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(5.2, 5.2), 2, stroke)
      ..drawCircle(const Offset(10.8, 10.8), 2, stroke)
      ..drawLine(const Offset(12, 3.4), const Offset(4, 12.6), stroke);
  }

  /// The generic currency sign, U+00A4 -- a circle with four rays.
  ///
  /// Deliberately not a dollar, and not a banknote either. The Currency preset
  /// takes its symbol from the running locale, so a glyph with a `$` in it is
  /// wrong everywhere the application is not running in English, and a button
  /// that prints one symbol while applying another is worse than an abstract
  /// mark. `¤` is the character Unicode provides for exactly this -- a currency
  /// whose symbol is not being named -- so the button is not being vague, it is
  /// being accurate.
  static void currency(Canvas canvas, Paint stroke) {
    const centre = Offset(8, 8);
    const radius = 3.3;
    canvas.drawCircle(centre, radius, stroke);
    for (var corner = 0; corner < 4; corner++) {
      final angle = math.pi / 4 + corner * math.pi / 2;
      final step = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + step * (radius - 0.2),
        centre + step * (radius + 2.4),
        stroke,
      );
    }
  }

  /// A comma, drawn large. The thousands separator is what the control adds,
  /// and at this size one mark reads where a sample number would not.
  ///
  /// Filled -- a head and a tail -- rather than stroked as a curve. A comma
  /// drawn as one open stroke has no weight at the top and reads as a hook or a
  /// numeral 2; the shape people recognise is a solid head with the tail
  /// falling away from it.
  static void commaStyle(Canvas canvas, Paint stroke) {
    final fill = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    canvas
      ..drawCircle(const Offset(8.1, 7), 2.4, fill)
      ..drawPath(
        Path()
          ..moveTo(6.2, 8.5)
          ..lineTo(10.3, 7.4)
          ..cubicTo(9.9, 10.2, 8.2, 12.1, 6.1, 13.4)
          ..close(),
        fill,
      );
  }

  /// A decimal point and its places, with an arrow for the direction.
  ///
  /// Right adds a place and left removes one, which is the reading order of
  /// the number underneath rather than an arbitrary pairing: a digit appears
  /// off the right-hand end.
  static void decimalIncrease(Canvas canvas, Paint stroke) {
    _decimal(canvas, stroke, pointingRight: true);
  }

  /// One decimal place fewer. See [decimalIncrease].
  static void decimalDecrease(Canvas canvas, Paint stroke) {
    _decimal(canvas, stroke, pointingRight: false);
  }

  static void _decimal(
    Canvas canvas,
    Paint stroke, {
    required bool pointingRight,
  }) {
    final fill = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    canvas
      ..drawCircle(const Offset(3.4, 12.2), 0.9, fill)
      ..drawOval(const Rect.fromLTRB(5.3, 8.6, 8.5, 13.6), stroke)
      ..drawOval(const Rect.fromLTRB(9.8, 8.6, 13, 13.6), stroke);

    const double tail = 4.4;
    const double head = 11.6;
    final double from = pointingRight ? tail : head;
    final double to = pointingRight ? head : tail;
    final double back = pointingRight ? to - 1.8 : to + 1.8;
    canvas
      ..drawLine(Offset(from, 4.2), Offset(to, 4.2), stroke)
      ..drawPath(
        Path()
          ..moveTo(back, 2.6)
          ..lineTo(to, 4.2)
          ..lineTo(back, 5.8),
        stroke,
      );
  }

  /// A capital sigma: AutoSum.
  static void sigma(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(11.6, 3.2)
        ..lineTo(4.4, 3.2)
        ..lineTo(9, 8)
        ..lineTo(4.4, 12.8)
        ..lineTo(11.6, 12.8),
      stroke,
    );
  }

  /// The *fx* mark a formula bar prints beside the box.
  static void fx(Canvas canvas, Paint stroke) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(3.4, 13.2)
          ..lineTo(5.4, 5)
          ..cubicTo(5.9, 2.8, 7.4, 2.4, 8.2, 3.4),
        stroke,
      )
      ..drawLine(const Offset(3.2, 7), const Offset(7.4, 7), stroke)
      ..drawLine(const Offset(9.4, 8.4), const Offset(13.4, 13.2), stroke)
      ..drawLine(const Offset(13.4, 8.4), const Offset(9.4, 13.2), stroke);
  }

  // Sort, as bars rather than as A-Z. The letters would be a Latin alphabet
  // baked into a glyph, in a kit whose applications are localised; three bars
  // growing or shrinking say the same thing in every script.

  /// Smallest first.
  static void sortAscending(Canvas canvas, Paint stroke) {
    _sort(canvas, stroke, growing: true);
  }

  /// Largest first.
  static void sortDescending(Canvas canvas, Paint stroke) {
    _sort(canvas, stroke, growing: false);
  }

  static void _sort(Canvas canvas, Paint stroke, {required bool growing}) {
    const widths = <double>[2.6, 4.6, 6.6];
    const rows = <double>[4, 8, 12];
    for (var i = 0; i < rows.length; i++) {
      final width = growing ? widths[i] : widths[widths.length - 1 - i];
      canvas.drawLine(
        Offset(6.9, rows[i]),
        Offset(6.9 + width, rows[i]),
        stroke,
      );
    }
    canvas
      ..drawLine(const Offset(3.4, 2.8), const Offset(3.4, 13.2), stroke)
      ..drawPath(
        Path()
          ..moveTo(1.9, 11.4)
          ..lineTo(3.4, 13.2)
          ..lineTo(4.9, 11.4),
        stroke,
      );
  }

  // Insert and delete, on both axes. Two strips of the sheet, and the mark for
  // what happens to a third: a plus where one arrives, a cross where one goes.
  // The strips are drawn filled so the mark sits against something solid --
  // outlined, the plus reads as a cell of the grid rather than as an action.

  /// A row added above.
  static void insertRow(Canvas canvas, Paint stroke) {
    _strips(canvas, stroke, horizontal: true, adding: true);
  }

  /// A row taken out.
  static void deleteRow(Canvas canvas, Paint stroke) {
    _strips(canvas, stroke, horizontal: true, adding: false);
  }

  /// A column added to the left.
  static void insertColumn(Canvas canvas, Paint stroke) {
    _strips(canvas, stroke, horizontal: false, adding: true);
  }

  /// A column taken out.
  static void deleteColumn(Canvas canvas, Paint stroke) {
    _strips(canvas, stroke, horizontal: false, adding: false);
  }

  static void _strips(
    Canvas canvas,
    Paint stroke, {
    required bool horizontal,
    required bool adding,
  }) {
    for (final near in const <double>[8.8, 11.8]) {
      final rect = horizontal
          ? Rect.fromLTRB(2.6, near, 13.4, near + 2.4)
          : Rect.fromLTRB(near, 2.6, near + 2.4, 13.4);
      canvas.drawRect(rect, stroke);
    }

    // The mark goes at the free end of the axis, which is where the new strip
    // would land: above the rows, to the left of the columns. It needs real
    // clearance from the first strip -- at a heavy weight a mark 1.5 units off
    // merges into it and the pair reads as one lump.
    final centre = horizontal ? const Offset(8, 4) : const Offset(4, 8);
    const double arm = 2.5;
    if (adding) {
      canvas
        ..drawLine(centre.translate(-arm, 0), centre.translate(arm, 0), stroke)
        ..drawLine(centre.translate(0, -arm), centre.translate(0, arm), stroke);
    } else {
      const double d = arm * 0.72;
      canvas
        ..drawLine(centre.translate(-d, -d), centre.translate(d, d), stroke)
        ..drawLine(centre.translate(d, -d), centre.translate(-d, d), stroke);
    }
  }

  /// A table whose first row is filled: the row that repeats at the top of
  /// every page the table runs onto.
  ///
  /// The fill is the whole glyph. Drawn as an outline it is [table] again, and
  /// what makes a header row a header row is that it is the one printed twice.
  static void tableHeaderRow(Canvas canvas, Paint stroke) {
    canvas.drawRect(
      const Rect.fromLTRB(2.5, 3, 13.5, 6.3),
      Paint()
        ..color = stroke.color
        ..style = PaintingStyle.fill,
    );
    table(canvas, stroke);
  }

  /// A sheet split into four panes, with the held corner filled.
  ///
  /// The split lines alone are not enough: a frame with a cross in it is a
  /// picture of *any* four-pane arrangement, and drawn beside [gridlines] at
  /// sixteen pixels the two were the same glyph. Filling the corner that stays
  /// put is the thing freezing actually does.
  static void freezePanes(Canvas canvas, Paint stroke) {
    canvas
      ..drawRect(
        const Rect.fromLTRB(2.6, 2.6, 6.3, 6.3),
        Paint()
          ..color = stroke.color
          ..style = PaintingStyle.fill,
      )
      ..drawRect(const Rect.fromLTRB(2.6, 2.6, 13.4, 13.4), stroke)
      ..drawLine(const Offset(2.6, 6.3), const Offset(13.4, 6.3), stroke)
      ..drawLine(const Offset(6.3, 2.6), const Offset(6.3, 13.4), stroke);
  }

  /// An even grid with no frame. [table] is a frame with a heading; this is the
  /// ruling itself, which is what the View toggle turns off.
  static void gridlines(Canvas canvas, Paint stroke) {
    for (final at in const <double>[2.6, 6.4, 9.9, 13.4]) {
      canvas
        ..drawLine(Offset(2.6, at), Offset(13.4, at), stroke)
        ..drawLine(Offset(at, 2.6), Offset(at, 13.4), stroke);
    }
  }

  // Charts, one per kind. Eight glyphs rather than one generic chart mark,
  // because the place they are needed is a gallery where all eight are offered
  // at once and the picture is the only thing telling them apart.
  //
  // The four that plot against axes share [_axes]; the two round ones and the
  // radar have no axes to draw, which is itself most of the distinction.

  /// The L an axis-plotted chart hangs on.
  static void _axes(Canvas canvas, Paint stroke) {
    canvas.drawPath(
      Path()
        ..moveTo(2.8, 2.4)
        ..lineTo(2.8, 13.2)
        ..lineTo(13.6, 13.2),
      stroke,
    );
  }

  /// Vertical bars.
  static void chartColumn(Canvas canvas, Paint stroke) {
    _axes(canvas, stroke);
    const bars = <(double, double)>[(4.4, 9.4), (7.6, 5.6), (10.8, 7.6)];
    for (final (left, top) in bars) {
      canvas.drawRect(Rect.fromLTRB(left, top, left + 2.4, 13.2), stroke);
    }
  }

  /// Horizontal bars: [chartColumn] on its side, as the two chart kinds are.
  static void chartBar(Canvas canvas, Paint stroke) {
    _axes(canvas, stroke);
    // Every bar starts at the axis and only its length differs, which is the
    // one thing a bar chart is. Drawn from 2.8 they sat *on* the axis stroke
    // and the left edges disappeared into it.
    const bars = <(double, double)>[(3.4, 7.2), (7, 10.4), (10.6, 8.2)];
    for (final (top, right) in bars) {
      canvas.drawRect(Rect.fromLTRB(2.8, top, right, top + 2.4), stroke);
    }
  }

  /// A polyline over axes, with no markers on it -- markers at this size are
  /// three dots that close up into the line.
  static void chartLine(Canvas canvas, Paint stroke) {
    _axes(canvas, stroke);
    canvas.drawPath(
      Path()
        ..moveTo(4.4, 10.4)
        ..lineTo(7, 6.2)
        ..lineTo(9.6, 8.8)
        ..lineTo(13, 3.6),
      stroke,
    );
  }

  /// The same polyline, filled down to the axis.
  static void chartArea(Canvas canvas, Paint stroke) {
    _axes(canvas, stroke);
    canvas.drawPath(
      Path()
        ..moveTo(2.8, 11.2)
        ..lineTo(6, 6.6)
        ..lineTo(9, 9.2)
        ..lineTo(13.4, 4)
        ..lineTo(13.4, 13.2)
        ..lineTo(2.8, 13.2)
        ..close(),
      stroke,
    );
  }

  /// Points with no line through them.
  static void chartScatter(Canvas canvas, Paint stroke) {
    _axes(canvas, stroke);
    final fill = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    const points = <Offset>[
      Offset(5.2, 10.4),
      Offset(6.8, 7),
      Offset(8.8, 9.4),
      Offset(10.6, 5.2),
      Offset(12.6, 7.8),
    ];
    for (final point in points) {
      canvas.drawCircle(point, 1.1, fill);
    }
  }

  /// A disc with one slice cut out of it.
  static void chartPie(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(8, 8), 5.4, stroke)
      ..drawLine(const Offset(8, 8), const Offset(8, 2.6), stroke)
      ..drawLine(const Offset(8, 8), const Offset(12.4, 11.1), stroke);
  }

  /// A ring with the same cut, which is the whole difference from [chartPie].
  static void chartDoughnut(Canvas canvas, Paint stroke) {
    canvas
      ..drawCircle(const Offset(8, 8), 5.4, stroke)
      ..drawCircle(const Offset(8, 8), 2.4, stroke)
      ..drawLine(const Offset(8, 2.6), const Offset(8, 5.6), stroke);
  }

  /// A pentagon web with a series plotted inside it.
  static void chartRadar(Canvas canvas, Paint stroke) {
    const centre = Offset(8, 8.2);
    Offset at(int corner, double radius) {
      final angle = -math.pi / 2 + corner * 2 * math.pi / 5;
      return centre + Offset(math.cos(angle), math.sin(angle)) * radius;
    }

    final web = Path()..moveTo(at(0, 5.6).dx, at(0, 5.6).dy);
    for (var corner = 1; corner < 5; corner++) {
      web.lineTo(at(corner, 5.6).dx, at(corner, 5.6).dy);
    }
    canvas.drawPath(web..close(), stroke);

    // Spokes rather than a plotted series.
    //
    // A series inside the web is what a radar chart actually shows, and it
    // cannot be drawn here: an irregular pentagon of radius one to three units
    // is three or four pixels across at a toolbar's size, and a 1.5-unit stroke
    // closes it into a knot. Tried at three different sizes, and it read as a
    // blot every time. The spokes are the half of the picture that survives,
    // and a spoked pentagon is what the shape is called after.
    for (var corner = 0; corner < 5; corner++) {
      canvas.drawLine(centre, at(corner, 5.6), stroke);
    }
  }
}

/// Renders a [SlateIconDraw] at a given size and colour.
class SlateIcon extends StatelessWidget {
  const SlateIcon(
    this.draw, {
    this.size,
    this.color,
    this.weight = 1.5,
    super.key,
  });

  final SlateIconDraw draw;
  final double? size;
  final Color? color;

  /// Stroke width on the 16-unit grid, so it scales with the glyph.
  final double weight;

  @override
  Widget build(BuildContext context) {
    final theme = context.slate;
    final resolved = size ?? theme.metrics.iconSize;
    return SizedBox.square(
      dimension: resolved,
      child: CustomPaint(
        painter: _SlateIconPainter(
          draw: draw,
          color: color ?? theme.palette.ink,
          weight: weight,
        ),
      ),
    );
  }
}

class _SlateIconPainter extends CustomPainter {
  const _SlateIconPainter({
    required this.draw,
    required this.color,
    required this.weight,
  });

  final SlateIconDraw draw;
  final Color color;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / SlateIcons.grid, size.height / SlateIcons.grid);
    draw(
      canvas,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeCap = ui.StrokeCap.round
        ..strokeJoin = ui.StrokeJoin.round
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SlateIconPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.weight != weight ||
      oldDelegate.draw != draw;
}

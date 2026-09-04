import 'package:flutter_test/flutter_test.dart';
import 'package:slate_ui/slate_ui.dart';

void main() {
  group('SlateMetrics', () {
    test('the standard metrics are the default constructor', () {
      const custom = SlateMetrics();
      expect(SlateMetrics.standard.rowHeight, custom.rowHeight);
      expect(SlateMetrics.standard.fontSize, custom.fontSize);
      expect(SlateMetrics.standard.iconSize, custom.iconSize);
    });

    test('scaled() multiplies every size', () {
      final big = SlateMetrics.standard.scaled(2);
      expect(big.rowHeight, SlateMetrics.standard.rowHeight * 2);
      expect(big.compactRowHeight, SlateMetrics.standard.compactRowHeight * 2);
      expect(big.controlHeight, SlateMetrics.standard.controlHeight * 2);
      expect(big.fieldHeight, SlateMetrics.standard.fieldHeight * 2);
      expect(big.buttonHeight, SlateMetrics.standard.buttonHeight * 2);
      expect(big.barHeight, SlateMetrics.standard.barHeight * 2);
      expect(big.windowBarHeight, SlateMetrics.standard.windowBarHeight * 2);
      expect(big.tabHeight, SlateMetrics.standard.tabHeight * 2);
      expect(big.ribbonHeight, SlateMetrics.standard.ribbonHeight * 2);
      expect(
        big.ribbonButtonHeight,
        SlateMetrics.standard.ribbonButtonHeight * 2,
      );
      expect(
        big.ribbonButtonMinWidth,
        SlateMetrics.standard.ribbonButtonMinWidth * 2,
      );
      expect(
        big.ribbonButtonMaxWidth,
        SlateMetrics.standard.ribbonButtonMaxWidth * 2,
      );
      expect(
        big.ribbonSplitActionHeight,
        SlateMetrics.standard.ribbonSplitActionHeight * 2,
      );
      expect(
        big.ribbonSplitChevronSize,
        SlateMetrics.standard.ribbonSplitChevronSize * 2,
      );
      expect(
        big.ribbonLauncherSize,
        SlateMetrics.standard.ribbonLauncherSize * 2,
      );
      expect(big.ribbonIconSize, SlateMetrics.standard.ribbonIconSize * 2);
      expect(big.ribbonGroupGap, SlateMetrics.standard.ribbonGroupGap * 2);
      expect(
        big.ribbonCaptionHeight,
        SlateMetrics.standard.ribbonCaptionHeight * 2,
      );
      expect(big.fontSize, SlateMetrics.standard.fontSize * 2);
      expect(big.smallFontSize, SlateMetrics.standard.smallFontSize * 2);
      expect(big.iconSize, SlateMetrics.standard.iconSize * 2);
      expect(big.gap, SlateMetrics.standard.gap * 2);
      expect(big.pad, SlateMetrics.standard.pad * 2);
    });

    test('scaled() leaves the corner radii alone', () {
      // A corner radius is a constant of the visual language, not a size.
      // Scaling it turns a denser build into a differently-shaped one.
      final big = SlateMetrics.standard.scaled(2);
      expect(big.radius, SlateMetrics.standard.radius);
      expect(big.popoverRadius, SlateMetrics.standard.popoverRadius);
    });

    test('scaled(1) is a no-op', () {
      final same = SlateMetrics.standard.scaled(1);
      expect(same.rowHeight, SlateMetrics.standard.rowHeight);
      expect(same.pad, SlateMetrics.standard.pad);
    });

    test('a menu row is taller than a value row', () {
      // A command carries a shortcut; a value does not, and paying for the
      // shortcut's height in a value list is what makes dropdowns loose.
      expect(
        SlateMetrics.standard.rowHeight,
        greaterThan(SlateMetrics.standard.compactRowHeight),
      );
    });

    test('a ribbon caption fits the style it is actually drawn in', () {
      // The caption row is a fixed height so the captions line up across the
      // band. Too short and every group clips its own name.
      //
      // Measured against sectionStyle, which is the style SlateRibbonGroup
      // hands the Text. Reading textStyle instead agrees with it only by
      // coincidence, and would go on agreeing after somebody gave the section
      // heading a line height of its own.
      const metrics = SlateMetrics.standard;
      const theme = SlateThemeData.dark();
      final caption = theme.sectionStyle;
      final line =
          (caption.fontSize ?? metrics.fontSize) * (caption.height ?? 1.0);
      expect(metrics.ribbonCaptionHeight, greaterThanOrEqualTo(line));
    });

    test('a ribbon button, its caption and the padding fit the band', () {
      // The gap belongs in the sum, because the widget puts it there:
      // SlateRibbonGroup pads its column by `gap / 2` above and below and
      // sizes the row the buttons sit in to
      // `ribbonHeight - gap - ribbonCaptionHeight`. Leaving the gap out claims
      // twelve pixels of slack where there are four, so the day somebody
      // raises `gap` this test stays green while every ribbon button overflows
      // its group.
      const metrics = SlateMetrics.standard;
      expect(
        metrics.ribbonButtonHeight + metrics.ribbonCaptionHeight + metrics.gap,
        lessThanOrEqualTo(metrics.ribbonHeight),
      );
    });

    test('a split ribbon command has two halves', () {
      // The menu half is the remainder, so an action half as tall as the cell
      // leaves nowhere for the label and the chevron to go.
      const metrics = SlateMetrics.standard;
      expect(
        metrics.ribbonSplitActionHeight,
        lessThan(metrics.ribbonButtonHeight),
      );
      expect(
        metrics.ribbonButtonHeight - metrics.ribbonSplitActionHeight,
        greaterThanOrEqualTo(metrics.smallFontSize),
      );
    });

    test('a dialog launcher fits the caption row it lives in', () {
      // There is nowhere else to put it. Growing it past the caption row means
      // growing the band, which moves every group in every ribbon.
      const metrics = SlateMetrics.standard;
      expect(
        metrics.ribbonLauncherSize,
        lessThanOrEqualTo(metrics.ribbonCaptionHeight),
      );
    });

    test('a ribbon command has room to grow', () {
      const metrics = SlateMetrics.standard;
      expect(
        metrics.ribbonButtonMinWidth,
        lessThan(metrics.ribbonButtonMaxWidth),
      );
    });

    test('small type is smaller than body type', () {
      expect(
        SlateMetrics.standard.smallFontSize,
        lessThan(SlateMetrics.standard.fontSize),
      );
    });
  });
}

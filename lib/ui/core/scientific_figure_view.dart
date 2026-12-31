import 'dart:math' as math;

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/app_models.dart';
import 'card_palette_spec.dart';

/// Publication-grade scientific figure renderer with dynamic numeric auto-scaling,
/// Y-axis reference ticks, balanced bar proportions, and 6-palette multi-tone styling.
class ScientificFigureView extends StatelessWidget {
  const ScientificFigureView({
    super.key,
    required this.figure,
    required this.scale,
    required this.palette,
  });

  final ScientificFigure figure;
  final double scale;
  final CardPaletteSpec palette;

  @override
  Widget build(BuildContext context) {
    final effectiveType = _resolveAvailableType();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        11 * scale,
        9 * scale,
        11 * scale,
        7 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Publication figure header + unit pill
          Row(
            children: [
              Expanded(
                child: Text(
                  figure.caption.isNotEmpty
                      ? figure.caption.toUpperCase()
                      : 'DỮ LIỆU NGHIÊN CỨU LÂM SÀNG',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 8.6 * scale,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.45,
                    color: palette.primary,
                  ),
                ),
              ),
              if (figure.unit.trim().isNotEmpty &&
                  effectiveType != ScientificVisualType.table) ...[
                SizedBox(width: 6 * scale),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6 * scale,
                    vertical: 1.5 * scale,
                  ),
                  decoration: BoxDecoration(
                    color: palette.badgeBg,
                    borderRadius: BorderRadius.circular(5 * scale),
                    border: Border.all(color: palette.badgeBorder, width: 0.8),
                  ),
                  child: Text(
                    'Đơn vị: ${figure.unit}',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 7.7 * scale,
                      fontWeight: FontWeight.w700,
                      color: palette.badgeFg,
                    ),
                  ),
                ),
              ],
            ],
          ),

          SizedBox(height: 6 * scale),

          Expanded(
            child: switch (effectiveType) {
              ScientificVisualType.barChart => _VerticalBarChart(
                figure: figure,
                scale: scale,
                palette: palette,
              ),
              ScientificVisualType.horizontalBar => _HorizontalBarChart(
                figure: figure,
                scale: scale,
                palette: palette,
              ),
              ScientificVisualType.lineChart => _ScientificLineChart(
                figure: figure,
                scale: scale,
                palette: palette,
              ),
              ScientificVisualType.table => _ClinicalBooktabsTable(
                figure: figure,
                scale: scale,
                palette: palette,
              ),
            },
          ),

          if (figure.sourceNote.trim().isNotEmpty) ...[
            SizedBox(height: 4 * scale),
            Text(
              figure.sourceNote,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.beVietnamPro(
                fontSize: 7.6 * scale,
                fontStyle: FontStyle.italic,
                color: palette.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  ScientificVisualType _resolveAvailableType() {
    if (figure.type == ScientificVisualType.table) {
      if (figure.hasTableData) return ScientificVisualType.table;
      if (figure.hasChartData) return ScientificVisualType.barChart;
    } else {
      if (figure.hasChartData) return figure.type;
      if (figure.hasTableData) return ScientificVisualType.table;
    }
    return ScientificVisualType.table;
  }
}

double _niceCeiling(double maxVal) {
  if (maxVal <= 0) return 10;
  final padded = maxVal * 1.15;
  final mag = math.pow(10, (math.log(padded) / math.ln10).floor()).toDouble();
  final norm = padded / mag;
  double nice;
  if (norm <= 1.2) {
    nice = 1.2;
  } else if (norm <= 1.5) {
    nice = 1.5;
  } else if (norm <= 2.0) {
    nice = 2.0;
  } else if (norm <= 2.5) {
    nice = 2.5;
  } else if (norm <= 3.0) {
    nice = 3.0;
  } else if (norm <= 4.0) {
    nice = 4.0;
  } else if (norm <= 5.0) {
    nice = 5.0;
  } else if (norm <= 6.0) {
    nice = 6.0;
  } else if (norm <= 8.0) {
    nice = 8.0;
  } else {
    nice = 10.0;
  }
  return nice * mag;
}

String _formatTick(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toStringAsFixed(1).replaceAll('.', ',');
}

class _VerticalBarChart extends StatelessWidget {
  const _VerticalBarChart({
    required this.figure,
    required this.scale,
    required this.palette,
  });

  final ScientificFigure figure;
  final double scale;
  final CardPaletteSpec palette;

  @override
  Widget build(BuildContext context) {
    final pts = figure.points.take(6).toList();
    final values = pts.map((p) => p.effectiveValue).toList();
    final rawMax = values.fold<double>(
      figure.referenceLineValue ?? 0,
      (prev, v) => math.max(prev, v),
    );
    final ceiling = _niceCeiling(rawMax <= 0 ? 10 : rawMax);
    final hasAnyHighlight = pts.any((p) => p.highlight);

    return LayoutBuilder(
      builder: (context, constraints) {
        final yAxisW = 26 * scale;
        final xAxisH = 22 * scale;
        final topValH = 16 * scale;
        final plotH = math.max(36.0, constraints.maxHeight - xAxisH);
        final maxBarH = math.max(24.0, plotH - topValH - 4 * scale);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Crisp Y-axis numeric ticks (top, mid, 0)
            SizedBox(
              width: yAxisW,
              child: Padding(
                padding: EdgeInsets.only(bottom: xAxisH, top: topValH * 0.4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTick(ceiling),
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 7.4 * scale,
                        color: palette.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _formatTick(ceiling / 2),
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 7.4 * scale,
                        color: palette.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '0',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 7.4 * scale,
                        color: palette.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 5 * scale),

            // Plot area
            Expanded(
              child: Stack(
                children: [
                  // Gridlines + optional reference line
                  Positioned(
                    left: 0,
                    right: 0,
                    top: topValH * 0.6,
                    bottom: xAxisH,
                    child: CustomPaint(
                      painter: _ChartGridPainter(
                        gridColor: palette.border,
                        referenceRatio: figure.referenceLineValue != null
                            ? (figure.referenceLineValue! / ceiling)
                                .clamp(0.05, 0.95)
                            : null,
                        referenceColor: palette.secondary,
                      ),
                    ),
                  ),

                  if (figure.referenceLineValue != null &&
                      figure.referenceLineLabel.isNotEmpty)
                    Positioned(
                      right: 2,
                      top: 0,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 5 * scale,
                          vertical: 1.5 * scale,
                        ),
                        decoration: BoxDecoration(
                          color: palette.secondary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(4 * scale),
                        ),
                        child: Text(
                          figure.referenceLineLabel,
                          style: GoogleFonts.beVietnamPro(
                            fontSize: 7.1 * scale,
                            fontWeight: FontWeight.w700,
                            color: palette.secondary,
                          ),
                        ),
                      ),
                    ),

                  // Bars + labels
                  Column(
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < pts.length; i++)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4 * scale,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal:
                                              figure.referenceLineValue != null
                                              ? 3 * scale
                                              : 0,
                                        ),
                                        decoration:
                                            figure.referenceLineValue != null &&
                                                !palette.isDark
                                            ? BoxDecoration(
                                                color: palette.surfaceBox
                                                    .withValues(alpha: 0.92),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      3 * scale,
                                                    ),
                                              )
                                            : null,
                                        child: Text(
                                          pts[i].formattedValue,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.beVietnamPro(
                                            fontSize: 9.2 * scale,
                                            fontWeight: FontWeight.w800,
                                            color: _barColor(
                                              i,
                                              pts[i],
                                              pts.length,
                                              hasAnyHighlight,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 3 * scale),
                                      ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: pts.length <= 2
                                              ? 56 * scale
                                              : 44 * scale,
                                        ),
                                        child: Container(
                                          width: double.infinity,
                                          height: values[i] <= 0
                                              ? 4 * scale
                                              : math.max(
                                                  6 * scale,
                                                  (values[i] / ceiling)
                                                          .clamp(0.03, 1.0) *
                                                      maxBarH,
                                                ),
                                          decoration: BoxDecoration(
                                            color: _barColor(
                                              i,
                                              pts[i],
                                              pts.length,
                                              hasAnyHighlight,
                                            ),
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(5 * scale),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        height: 1.2,
                        color: palette.inkMuted.withValues(alpha: 0.45),
                      ),
                      SizedBox(
                        height: xAxisH - 1.2,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            for (final pt in pts)
                              Expanded(
                                child: Text(
                                  pt.label,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 8.4 * scale,
                                    fontWeight: pt.highlight
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: palette.inkSecondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Color _barColor(
    int index,
    ChartDataPoint pt,
    int total,
    bool hasAnyHighlight,
  ) {
    // For 2-column direct comparison (e.g., Myth vs Reality), give crisp
    // high-contrast primary vs secondary editorial hues!
    if (total == 2) {
      if (pt.highlight) return palette.primary;
      return index == 0 ? palette.secondary : palette.mutedBar;
    }
    if (pt.highlight) return palette.primary;
    if (!hasAnyHighlight) {
      return index.isEven
          ? palette.primary.withValues(alpha: 0.85)
          : palette.secondary.withValues(alpha: 0.82);
    }
    return index == 0 ? palette.secondary.withValues(alpha: 0.72) : palette.mutedBar;
  }
}

class _HorizontalBarChart extends StatelessWidget {
  const _HorizontalBarChart({
    required this.figure,
    required this.scale,
    required this.palette,
  });

  final ScientificFigure figure;
  final double scale;
  final CardPaletteSpec palette;

  @override
  Widget build(BuildContext context) {
    final pts = figure.points.take(5).toList();
    final values = pts.map((p) => p.effectiveValue).toList();
    final rawMax = values.fold<double>(0, (prev, v) => math.max(prev, v));
    final ceiling = rawMax <= 0 ? 10.0 : rawMax * 1.08;
    final trackBg = palette.isDark
        ? Colors.white.withValues(alpha: 0.08)
        : palette.border.withValues(alpha: 0.45);

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var i = 0; i < pts.length; i++)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 2.2 * scale),
            child: Row(
              children: [
                SizedBox(
                  width: 92 * scale,
                  child: Text(
                    pts[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 8.8 * scale,
                      fontWeight:
                          pts[i].highlight ? FontWeight.w700 : FontWeight.w600,
                      color: palette.ink.withValues(
                        alpha: pts[i].highlight ? 1 : 0.85,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 6 * scale),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final ratio = values[i] <= 0
                          ? 0.04
                          : (values[i] / ceiling).clamp(0.06, 1.0);
                      final barColor = pts[i].highlight
                          ? palette.primary
                          : (pts.length == 2
                              ? palette.secondary
                              : palette.mutedBar);
                      return Container(
                        height: 12 * scale,
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: trackBg,
                          borderRadius: BorderRadius.circular(4 * scale),
                        ),
                        child: Container(
                          width: c.maxWidth * ratio,
                          height: 12 * scale,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(4 * scale),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: 7 * scale),
                SizedBox(
                  width: 38 * scale,
                  child: Text(
                    pts[i].formattedValue,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 9.0 * scale,
                      fontWeight: FontWeight.w800,
                      color: pts[i].highlight ? palette.primary : palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScientificLineChart extends StatelessWidget {
  const _ScientificLineChart({
    required this.figure,
    required this.scale,
    required this.palette,
  });

  final ScientificFigure figure;
  final double scale;
  final CardPaletteSpec palette;

  @override
  Widget build(BuildContext context) {
    final pts = figure.points.take(7).toList();
    final values = pts.map((p) => p.effectiveValue).toList();
    final rawMax = values.fold<double>(0, (p, v) => math.max(p, v));
    final ceiling = _niceCeiling(rawMax <= 0 ? 10 : rawMax);
    final yAxisW = 26 * scale;
    final xAxisH = 20 * scale;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: yAxisW,
          child: Padding(
            padding: EdgeInsets.only(bottom: xAxisH, top: 14 * scale),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatTick(ceiling),
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 7.4 * scale,
                    color: palette.inkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _formatTick(ceiling / 2),
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 7.4 * scale,
                    color: palette.inkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '0',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 7.4 * scale,
                    color: palette.inkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 4 * scale),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: CustomPaint(
                  painter: _ScientificLinePainter(
                    points: pts,
                    values: values,
                    ceiling: ceiling,
                    lineColor: palette.primary,
                    highlightColor: palette.secondary,
                    gridColor: palette.border,
                    valueTextColor: palette.ink,
                    scale: scale,
                  ),
                  size: Size.infinite,
                ),
              ),
              SizedBox(
                height: xAxisH,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final pt in pts)
                      Expanded(
                        child: Text(
                          pt.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.beVietnamPro(
                            fontSize: 8.3 * scale,
                            fontWeight: pt.highlight
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: palette.inkSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ClinicalBooktabsTable extends StatelessWidget {
  const _ClinicalBooktabsTable({
    required this.figure,
    required this.scale,
    required this.palette,
  });

  final ScientificFigure figure;
  final double scale;
  final CardPaletteSpec palette;

  @override
  Widget build(BuildContext context) {
    final headers = figure.tableHeaders.take(3).toList();
    final rows = figure.tableRows.take(4).toList();
    final altRowBg = palette.isDark
        ? Colors.white.withValues(alpha: 0.06)
        : palette.badgeBg.withValues(alpha: 0.55);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(height: 1.8, color: palette.primary),
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: 5 * scale,
            horizontal: 5 * scale,
          ),
          child: Row(
            children: [
              for (var c = 0; c < headers.length; c++)
                Expanded(
                  flex: c == 0 ? 11 : 10,
                  child: Text(
                    headers[c],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 8.4 * scale,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(height: 1.0, color: palette.primary.withValues(alpha: 0.45)),
        for (var r = 0; r < rows.length; r++)
          Container(
            color: r.isOdd ? altRowBg : Colors.transparent,
            padding: EdgeInsets.symmetric(
              vertical: 5.2 * scale,
              horizontal: 5 * scale,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < headers.length; c++)
                  Expanded(
                    flex: c == 0 ? 11 : 10,
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: c == headers.length - 1 ? 0 : 4 * scale,
                      ),
                      child: Text(
                        c < rows[r].length ? rows[r][c] : '—',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 8.3 * scale,
                          height: 1.25,
                          fontWeight:
                              c == 0 ? FontWeight.w700 : FontWeight.w500,
                          color: palette.ink.withValues(
                            alpha: c == 0 ? 0.96 : 0.86,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Container(height: 1.5, color: palette.border),
      ],
    );
  }
}

class _ChartGridPainter extends CustomPainter {
  const _ChartGridPainter({
    required this.gridColor,
    required this.referenceColor,
    this.referenceRatio,
  });

  final Color gridColor;
  final Color referenceColor;
  final double? referenceRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.72)
      ..strokeWidth = 0.8;

    for (final ratio in [0.0, 0.5]) {
      final y = size.height * ratio;
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (referenceRatio != null) {
      final refY = size.height * (1 - referenceRatio!);
      final refPaint = Paint()
        ..color = referenceColor.withValues(alpha: 0.85)
        ..strokeWidth = 1.4;
      _drawDashedLine(
        canvas,
        Offset(0, refY),
        Offset(size.width, refY),
        refPaint,
        dashWidth: 5,
        dashSpace: 3,
      );
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    double dashWidth = 3.5,
    double dashSpace = 3.5,
  }) {
    var x = start.dx;
    while (x < end.dx) {
      final next = math.min(x + dashWidth, end.dx);
      canvas.drawLine(Offset(x, start.dy), Offset(next, end.dy), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _ChartGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor ||
      oldDelegate.referenceRatio != referenceRatio;
}

class _ScientificLinePainter extends CustomPainter {
  const _ScientificLinePainter({
    required this.points,
    required this.values,
    required this.ceiling,
    required this.lineColor,
    required this.highlightColor,
    required this.gridColor,
    required this.valueTextColor,
    required this.scale,
  });

  final List<ChartDataPoint> points;
  final List<double> values;
  final double ceiling;
  final Color lineColor;
  final Color highlightColor;
  final Color gridColor;
  final Color valueTextColor;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final topPad = 18 * scale;
    final bottomPad = 6 * scale;
    final leftPad = 18 * scale;
    final rightPad = 18 * scale;

    final plotH = math.max(20.0, size.height - topPad - bottomPad);
    final plotW = math.max(20.0, size.width - leftPad - rightPad);

    // Gridlines at 100%, 50%, 0%
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.72)
      ..strokeWidth = 0.85;
    for (final r in [0.0, 0.5, 1.0]) {
      final y = topPad + plotH * r;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = leftPad + plotW * (i / (points.length - 1));
      final norm = (values[i] / ceiling).clamp(0.0, 1.0);
      final y = topPad + plotH * (1 - norm);
      coords.add(Offset(x, y));
    }

    // Translucent area under curve
    final area = Path()..moveTo(coords.first.dx, topPad + plotH);
    for (final c in coords) {
      area.lineTo(c.dx, c.dy);
    }
    area
      ..lineTo(coords.last.dx, topPad + plotH)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.22),
            lineColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, topPad, size.width, plotH)),
    );

    // Crisp clinical polyline
    final linePath = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 1; i < coords.length; i++) {
      linePath.lineTo(coords[i].dx, coords[i].dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6 * scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Data point markers + exact values
    for (var i = 0; i < coords.length; i++) {
      final pt = points[i];
      final c = coords[i];
      final dotColor = pt.highlight ? highlightColor : lineColor;

      canvas.drawCircle(
        c,
        (pt.highlight ? 5.2 : 4.0) * scale,
        Paint()..color = dotColor,
      );
      canvas.drawCircle(
        c,
        (pt.highlight ? 2.3 : 1.8) * scale,
        Paint()..color = Colors.white,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: pt.formattedValue,
          style: GoogleFonts.beVietnamPro(
            fontSize: 8.8 * scale,
            fontWeight: FontWeight.w800,
            color: pt.highlight ? dotColor : valueTextColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final dx = (c.dx - tp.width / 2).clamp(2.0, size.width - tp.width - 2.0);
      final dy = math.max(1.0, c.dy - tp.height - 5 * scale);
      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _ScientificLinePainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.values != values ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.ceiling != ceiling;
}

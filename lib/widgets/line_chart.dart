import 'package:flutter/material.dart';

/// Petit graphique en courbe, sans bibliothèque externe.
/// [values] : une valeur par point (entre [minY] et [maxY]) ; [target] : ligne pointillée (objectif).
class MiniLineChart extends StatelessWidget {
  final List<double> values;
  final double minY, maxY, height;
  final double? target;
  final Color? color;

  const MiniLineChart({
    super.key,
    required this.values,
    this.minY = 0,
    this.maxY = 100,
    this.height = 140,
    this.target,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ChartPainter(
          values: values,
          minY: minY,
          maxY: maxY,
          target: target,
          lineColor: color ?? scheme.primary,
          gridColor: scheme.outlineVariant,
          targetColor: Colors.orange,
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> values;
  final double minY, maxY;
  final double? target;
  final Color lineColor, gridColor, targetColor;

  _ChartPainter({
    required this.values,
    required this.minY,
    required this.maxY,
    required this.target,
    required this.lineColor,
    required this.gridColor,
    required this.targetColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 28.0, padR = 8.0, padT = 8.0, padB = 8.0;
    final w = size.width - padL - padR;
    final h = size.height - padT - padB;
    final range = (maxY - minY) == 0 ? 1.0 : (maxY - minY);

    double yOf(double v) =>
        padT + h - ((v.clamp(minY, maxY).toDouble()) - minY) / range * h;

    // Grille + repères
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (final v in [minY, (minY + maxY) / 2, maxY]) {
      final y = yOf(v);
      canvas.drawLine(Offset(padL, y), Offset(size.width - padR, y), grid);
      tp.text = TextSpan(
          text: v.round().toString(),
          style: TextStyle(fontSize: 10, color: gridColor));
      tp.layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // Ligne d'objectif (pointillés)
    if (target != null) {
      final paint = Paint()
        ..color = targetColor
        ..strokeWidth = 1.5;
      final y = yOf(target!);
      for (double x = padL; x < size.width - padR; x += 10) {
        canvas.drawLine(Offset(x, y), Offset((x + 5).clamp(padL, size.width - padR).toDouble(), y), paint);
      }
    }

    if (values.isEmpty) return;

    Offset point(int i) {
      final x = values.length == 1 ? padL + w / 2 : padL + w * i / (values.length - 1);
      return Offset(x, yOf(values[i]));
    }

    final line = Path()..moveTo(point(0).dx, point(0).dy);
    for (int i = 1; i < values.length; i++) {
      line.lineTo(point(i).dx, point(i).dy);
    }

    // Zone sous la courbe
    final fill = Path.from(line)
      ..lineTo(point(values.length - 1).dx, padT + h)
      ..lineTo(point(0).dx, padT + h)
      ..close();
    canvas.drawPath(fill, Paint()..color = lineColor.withValues(alpha: 0.12));

    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Points
    final dot = Paint()..color = lineColor;
    for (int i = 0; i < values.length; i++) {
      canvas.drawCircle(point(i), 3.5, dot);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.values != values || old.target != target || old.lineColor != lineColor;
}
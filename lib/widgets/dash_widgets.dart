import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';

// ───────────────────────── Helpers ─────────────────────────

/// Vert = solide, orange = en cours, rouge = à améliorer.
Color scoreColor(double v) => v >= 70
    ? AppColors.success
    : v >= 40
    ? AppColors.warning
    : AppColors.danger;

String levelLabel(double v) => v >= 70
    ? 'Avancé'
    : v >= 40
    ? 'Intermédiaire'
    : 'Débutant';

// ───────────────────────── Cartes & titres ─────────────────────────

class DashCard extends StatelessWidget {
  const DashCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(20);
    return Ink(
      decoration: BoxDecoration(
        color: gradient == null ? p.card : null,
        gradient: gradient,
        borderRadius: radius,
        border: gradient == null ? Border.all(color: p.cardBorder) : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

const heroGradient = LinearGradient(
  colors: [AppColors.primary, AppColors.secondary],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      style: t.bodySmall?.copyWith(color: p.textSecondary)),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.color, this.filled = false});
  final String text;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: filled ? Colors.white : color,
        ),
      ),
    );
  }
}

class PriorityPill extends StatelessWidget {
  const PriorityPill(this.priority, {super.key});
  final String priority;

  @override
  Widget build(BuildContext context) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return const Pill('À faire en priorité', color: AppColors.danger);
      case 'MEDIUM':
        return const Pill('Conseillé', color: AppColors.warning);
      default:
        return const Pill('Facultatif', color: AppColors.success);
    }
  }
}

// ───────────────────────── KPI & actions rapides ─────────────────────────

/// Chiffre clé avec animation de comptage.
class KpiTile extends StatelessWidget {
  const KpiTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = context.palette;
    return DashCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Text('$v',
                style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          ),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.bodySmall?.copyWith(color: p.textSecondary)),
        ],
      ),
    );
  }
}

class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Barre de progression ─────────────────────────

class MetricBar extends StatelessWidget {
  const MetricBar({
    super.key,
    required this.label,
    required this.value, // 0..100
    required this.color,
    this.valueText,
    this.hint,
  });

  final String label;
  final double value;
  final Color color;
  final String? valueText;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final v = value.clamp(0, 100).toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
              ),
              Text(valueText ?? '${v.round()}%',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(height: 9, color: p.cardBorder),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: v / 100),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (_, f, __) => FractionallySizedBox(
                    widthFactor: f,
                    child: Container(
                      height: 9,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [color.withValues(alpha: 0.7), color]),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint!,
                style: TextStyle(fontSize: 12, color: p.textSecondary)),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────── Anneau de score ─────────────────────────

class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.value, // 0..100
    this.size = 130,
    this.stroke = 12,
    this.onDark = false,
    this.caption = 'Score global',
  });

  final double value;
  final double size;
  final double stroke;
  final bool onDark;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = onDark ? Colors.white : p.textPrimary;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 100) / 100),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(
            progress: t,
            stroke: stroke,
            track: onDark ? Colors.white.withValues(alpha: 0.25) : p.cardBorder,
            c1: onDark ? Colors.white : AppColors.primary,
            c2: onDark ? Colors.white : AppColors.action,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${(t * 100).round()}%',
                    style: TextStyle(
                        fontSize: size * 0.24,
                        fontWeight: FontWeight.w800,
                        color: fg)),
                Text(caption,
                    style: TextStyle(
                        fontSize: size * 0.09,
                        color: fg.withValues(alpha: 0.75))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.stroke,
    required this.track,
    required this.c1,
    required this.c2,
  });

  final double progress, stroke;
  final Color track, c1, c2;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = Rect.fromLTWH(
        stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    canvas.drawArc(
      r,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (progress <= 0) return;
    canvas.drawArc(
      r,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: 2 * math.pi,
          colors: [c1, c2],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress || o.track != track || o.c1 != c1 || o.c2 != c2;
}

// ───────────────────────── Courbe d'évolution ─────────────────────────

class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.values, // 0..100
    required this.labels,
    this.height = 160,
  });

  final List<double> values;
  final List<String> labels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _TrendPainter(
            values: values,
            labels: labels,
            progress: t,
            line: AppColors.primary,
            grid: p.cardBorder,
            text: p.textSecondary,
            dotFill: p.card,
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.labels,
    required this.progress,
    required this.line,
    required this.grid,
    required this.text,
    required this.dotFill,
  });

  final List<double> values;
  final List<String> labels;
  final double progress;
  final Color line, grid, text, dotFill;

  void _label(Canvas c, String s, Offset o,
      {bool center = false, bool bold = false, Color? color, double size = 10}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          color: color ?? text,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center ? o - Offset(tp.width / 2, 0) : o);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const left = 30.0, right = 14.0, top = 14.0, bottom = 22.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final g in [0, 50, 100]) {
      final y = top + h * (1 - g / 100);
      canvas.drawLine(Offset(left, y), Offset(left + w, y), gridPaint);
      _label(canvas, '$g', Offset(0, y - 6));
    }

    final n = values.length;
    final dx = n > 1 ? w / (n - 1) : 0.0;
    final pts = <Offset>[
      for (var i = 0; i < n; i++)
        Offset(
          n > 1 ? left + dx * i : left + w / 2,
          top + h * (1 - values[i].clamp(0, 100) / 100),
        ),
    ];

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, left + w * progress + right, size.height));

    if (n > 1) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < n; i++) {
        final cx = (pts[i - 1].dx + pts[i].dx) / 2;
        path.cubicTo(cx, pts[i - 1].dy, cx, pts[i].dy, pts[i].dx, pts[i].dy);
      }
      final fill = Path.from(path)
        ..lineTo(pts.last.dx, top + h)
        ..lineTo(pts.first.dx, top + h)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [line.withValues(alpha: 0.28), line.withValues(alpha: 0)],
          ).createShader(Rect.fromLTWH(0, top, size.width, h)),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = line,
      );
    }

    for (var i = 0; i < n; i++) {
      final last = i == n - 1;
      canvas.drawCircle(pts[i], last ? 6 : 4, Paint()..color = dotFill);
      canvas.drawCircle(
        pts[i],
        last ? 6 : 4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = last ? 3 : 2
          ..color = line,
      );
      if (last) {
        _label(canvas, '${values[i].round()}', pts[i] - const Offset(0, 22),
            center: true, bold: true, color: line, size: 12);
      }
      if (i < labels.length && (n <= 5 || i == 0 || last || i % 2 == 0)) {
        _label(canvas, labels[i], Offset(pts[i].dx, size.height - 14),
            center: true);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrendPainter o) =>
      o.progress != progress || o.values != values || o.labels != labels;
}

// ───────────────────────── Donut ─────────────────────────

class DonutSegment {
  const DonutSegment(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.segments,
    required this.centerValue,
    required this.centerLabel,
    this.size = 150,
    this.stroke = 22,
  });

  final List<DonutSegment> segments;
  final String centerValue;
  final String centerLabel;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, t, __) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _DonutPainter(segments, t, stroke, p.cardBorder),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(centerValue,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800)),
                Text(centerLabel,
                    style: TextStyle(fontSize: 11.5, color: p.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments, this.progress, this.stroke, this.track);
  final List<DonutSegment> segments;
  final double progress, stroke;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(
        stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(r, 0, 2 * math.pi, false, base..color = track);

    final total = segments.fold<double>(0, (s, e) => s + e.value);
    if (total <= 0) return;
    final visible = segments.where((s) => s.value > 0).toList();
    final gap = visible.length > 1 ? 0.05 : 0.0;
    var start = -math.pi / 2;
    for (final s in visible) {
      final full = s.value / total * 2 * math.pi;
      final sweep = math.max(0.0, full * progress - gap);
      canvas.drawArc(r, start + gap / 2, sweep, false, base..color = s.color);
      start += full * progress;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter o) =>
      o.progress != progress || o.segments != segments;
}

class LegendRow extends StatelessWidget {
  const LegendRow({
    super.key,
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Text(value,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ],
      ),
    );
  }
}

// ───────────────────────── États vides / erreurs ─────────────────────────

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.color = AppColors.primary,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DashCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 12),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textSecondary)),
          if (actionLabel != null) ...[
            const SizedBox(height: 14),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
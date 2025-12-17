import 'package:flutter/material.dart';

class LineChart extends StatelessWidget {
  final List<double> values;
  final String label;

  const LineChart({super.key, required this.values, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 220,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineChartPainter(
              values: values,
              axisColor: Theme.of(context).colorScheme.outline.withValues(alpha: 0.8),
              lineColor: Theme.of(context).colorScheme.primary,
              textColor: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color axisColor;
  final Color lineColor;
  final Color textColor;

  _LineChartPainter({
    required this.values,
    required this.axisColor,
    required this.lineColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const padL = 40.0;
    const padR = 16.0;
    const padT = 12.0;
    const padB = 28.0;

    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;

    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    final rangeY = (maxY - minY).abs() < 1e-9 ? 1.0 : (maxY - minY);

    final axisPaint = Paint()
      ..color = axisColor
      ..strokeWidth = 1;

    // axes
    final origin = Offset(padL, padT + plotH);
    canvas.drawLine(origin, Offset(padL + plotW, padT + plotH), axisPaint);
    canvas.drawLine(origin, Offset(padL, padT), axisPaint);

    // labels
    final tp1 = TextPainter(
      text: TextSpan(text: maxY.toStringAsFixed(1), style: TextStyle(color: textColor, fontSize: 11)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp1.paint(canvas, Offset(4, padT - 2));

    final tp2 = TextPainter(
      text: TextSpan(text: minY.toStringAsFixed(1), style: TextStyle(color: textColor, fontSize: 11)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp2.paint(canvas, Offset(4, padT + plotH - 10));

    // line
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    Offset mapPoint(int i) {
      final x = padL + plotW * (i / (values.length - 1));
      final y = padT + plotH * (1 - (values[i] - minY) / rangeY);
      return Offset(x, y);
    }

    final path = Path()..moveTo(mapPoint(0).dx, mapPoint(0).dy);
    for (int i = 1; i < values.length; i++) {
      final p = mapPoint(i);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.axisColor != axisColor ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.textColor != textColor;
  }
}

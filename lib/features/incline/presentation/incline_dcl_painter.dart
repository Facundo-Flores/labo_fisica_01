import 'dart:math';
import 'package:flutter/material.dart';
import 'incline_state.dart';

class InclineDclPainter extends CustomPainter {
  final InclineState st;
  InclineDclPainter(this.st);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);

    final theta = st.angleDeg * pi / 180.0;
    const margin = 24.0;

    final axisPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.85)
      ..strokeWidth = 2;

    // Plano encuadrado dentro del canvas
    final base = Offset(margin, size.height - margin);
    final usableW = size.width - 2 * margin;
    final usableH = size.height - 2 * margin;

    final maxLenByH = usableH / max(1e-6, sin(theta));
    final len = min(usableW / max(1e-6, cos(theta)), maxLenByH);

    final tip = Offset(base.dx + len * cos(theta), base.dy - len * sin(theta));

    final p1 = base;
    final p2 = tip;

    // Plano
    canvas.drawLine(p1, p2, axisPaint);

    // Vectores unitarios del sistema del plano
    final planeVec = (p2 - p1);
    final planeLen = planeVec.distance;
    final ux = planeVec.dx / planeLen;
    final uy = planeVec.dy / planeLen;

    // normal unitaria (perpendicular al plano)
    var nx = -uy;
    var ny = ux;

    // Aseguramos que apunte hacia afuera del plano (aprox hacia arriba en pantalla)
    if (ny > 0) {
      nx = -nx;
      ny = -ny;
    }

    // Centro del bloque
    final mid = Offset.lerp(p1, p2, 0.55)!;

    // Bloque orientado al plano
    const halfAlong = 28.0;
    const halfNormal = 18.0;

    Offset onAxes(double along, double normal) => Offset(
      mid.dx + along * ux + normal * nx,
      mid.dy + along * uy + normal * ny,
    );

    final rectPath = Path()
      ..moveTo(
        onAxes(-halfAlong, -halfNormal).dx,
        onAxes(-halfAlong, -halfNormal).dy,
      )
      ..lineTo(
        onAxes(halfAlong, -halfNormal).dx,
        onAxes(halfAlong, -halfNormal).dy,
      )
      ..lineTo(
        onAxes(halfAlong, halfNormal).dx,
        onAxes(halfAlong, halfNormal).dy,
      )
      ..lineTo(
        onAxes(-halfAlong, halfNormal).dx,
        onAxes(-halfAlong, halfNormal).dy,
      )
      ..close();

    canvas.drawPath(
      rectPath,
      Paint()..color = Colors.blue.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      rectPath,
      Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Ángulo del plano (θ)
    _drawThetaArc(canvas, p1, theta);

    // Si todavía no hay resultados, sólo dibujamos plano + bloque + ángulo.
    if (st.weight == null ||
        st.normal == null ||
        st.friction == null ||
        st.px == null ||
        st.py == null) {
      return;
    }

    // Escala para flechas
    final maxF = [
      st.weight!.abs(),
      st.normal!.abs(),
      st.friction!.abs(),
      st.px!.abs(),
      st.py!.abs(),
    ].reduce(max);

    final scale = maxF == 0 ? 1.0 : (80.0 / maxF);

    // Helpers de flechas
    void arrow({
      required Offset from,
      required Offset to,
      required String label,
      required Color color,
    }) {
      final p = Paint()
        ..color = color
        ..strokeWidth = 2.4;
      canvas.drawLine(from, to, p);

      final ang = atan2(to.dy - from.dy, to.dx - from.dx);
      const s = 9.0;
      final a1 = Offset(
        to.dx - s * cos(ang - pi / 6),
        to.dy - s * sin(ang - pi / 6),
      );
      final a2 = Offset(
        to.dx - s * cos(ang + pi / 6),
        to.dy - s * sin(ang + pi / 6),
      );
      final head = Path()
        ..moveTo(to.dx, to.dy)
        ..lineTo(a1.dx, a1.dy)
        ..lineTo(a2.dx, a2.dy)
        ..close();
      canvas.drawPath(head, Paint()..color = color);

      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final pos = to + const Offset(8, -18);

      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(pos.dx - 4, pos.dy - 2, tp.width + 8, tp.height + 4),
        const Radius.circular(6),
      );

      canvas.drawRRect(
        bg,
        Paint()..color = Colors.black.withValues(alpha: 0.35),
      );
      tp.paint(canvas, pos);
    }

    void dashedLine(
      Canvas canvas,
      Offset a,
      Offset b,
      Paint paint, {
      double dash = 6,
      double gap = 5,
    }) {
      final dx = b.dx - a.dx;
      final dy = b.dy - a.dy;
      final dist = sqrt(dx * dx + dy * dy);
      if (dist < 1e-6) return;

      final ux = dx / dist;
      final uy = dy / dist;

      double t = 0;
      while (t < dist) {
        final t2 = min(t + dash, dist);
        final p1 = Offset(a.dx + ux * t, a.dy + uy * t);
        final p2 = Offset(a.dx + ux * t2, a.dy + uy * t2);
        canvas.drawLine(p1, p2, paint);
        t += dash + gap;
      }
    }

    // --- Fuerzas principales ---
    // Peso P (vertical hacia abajo)
    final P = st.weight!.abs() * scale;
    final endP = mid + Offset(0, P);
    arrow(from: mid, to: endP, label: 'P', color: Colors.red);

    // Normal N (hacia afuera del plano)
    final N = st.normal!.abs() * scale;
    final endN = mid + Offset(nx, ny) * N;
    arrow(from: mid, to: endN, label: 'N', color: Colors.green);

    // Rozamiento Fr (sobre el plano, hacia arriba si la tendencia es bajar)
    final Fr = st.friction!.abs() * scale;
    final endFr = mid - Offset(ux, uy) * Fr;
    arrow(from: mid, to: endFr, label: 'Fr', color: Colors.orange);

    // --- Componentes del peso (didáctico) ---
    // Px: paralela al plano (hacia abajo del plano)
    final Px = st.px!.abs() * scale;
    final endPx = mid + Offset(ux, uy) * Px;
    arrow(from: mid, to: endPx, label: 'Pₓ', color: Colors.purple);

    // Py: perpendicular al plano (hacia el plano, opuesta a la normal)
    final Py = st.py!.abs() * scale;
    final endPy = mid - Offset(nx, ny) * Py;
    arrow(from: mid, to: endPy, label: 'Pᵧ', color: Colors.teal);

    // --- Paralelogramo punteado para mostrar la descomposición ---
    final dashed = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    dashedLine(canvas, endPx, endP, dashed);
    dashedLine(canvas, endPy, endP, dashed);

    // suave (opcional): las propias componentes en punteado tenue
    final dashedSoft = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..strokeWidth = 1.6;

    dashedLine(canvas, mid, endPx, dashedSoft, dash: 5, gap: 6);
    dashedLine(canvas, mid, endPy, dashedSoft, dash: 5, gap: 6);

    // Mini marcador de 90° entre plano y normal
    _drawRightAngleMarker(canvas, mid, Offset(ux, uy), Offset(nx, ny));
  }

  // Arco del ángulo θ en la base del plano
  void _drawThetaArc(Canvas canvas, Offset base, double theta) {
    final arcPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    const r = 40.0;
    final rect = Rect.fromCircle(center: base, radius: r);

    // desde horizontal (0) hacia arriba: arco negativo
    canvas.drawArc(rect, 0, -theta, false, arcPaint);

    final tp = TextPainter(
      text: TextSpan(
        text: 'θ',
        style: TextStyle(
          color: Colors.grey.shade800,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final tx = base.dx + (r + 8) * cos(theta / 2);
    final ty = base.dy - (r + 8) * sin(theta / 2);
    tp.paint(canvas, Offset(tx, ty));
  }

  // Marcador de ángulo recto entre plano y normal
  void _drawRightAngleMarker(
    Canvas canvas,
    Offset origin,
    Offset uPlane,
    Offset uNormal,
  ) {
    final p = Paint()
      ..color = Colors.grey.withValues(alpha: 0.7)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const s = 18.0;
    final a = origin + uPlane * s;
    final b = origin + uNormal * s;
    final c = a + uNormal * s;

    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(b.dx, b.dy);

    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant InclineDclPainter oldDelegate) =>
      oldDelegate.st != st;
}

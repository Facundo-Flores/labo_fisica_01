import 'dart:math';

class InclineResult {
  final bool moves;
  final bool usesDynamic;
  final double weight;
  final double px;
  final double py;
  final double normal;
  final double fsMax;
  final double friction;
  final double fNet;
  final double a;

  InclineResult({
    required this.moves,
    required this.usesDynamic,
    required this.weight,
    required this.px,
    required this.py,
    required this.normal,
    required this.fsMax,
    required this.friction,
    required this.fNet,
    required this.a,
  });
}

InclineResult solveIncline({
  required double m,
  required double angleDeg,
  required double muS,
  required double muK,
  required double g,
}) {
  final theta = angleDeg * pi / 180;
  final weight = m * g;

  // Convención: eje paralelo al plano, positivo hacia abajo
  final px = weight * sin(theta);
  final py = weight * cos(theta);

  final normal = py;
  final fsMax = muS * normal;

  // Si px <= fsMax, se puede quedar en reposo
  if (px.abs() <= fsMax) {
    return InclineResult(
      moves: false,
      usesDynamic: false,
      weight: weight,
      px: px,
      py: py,
      normal: normal,
      fsMax: fsMax,
      friction: px, // estático: equilibra px (opuesto en sentido)
      fNet: 0,
      a: 0,
    );
  }

  // Si se mueve: rozamiento dinámico
  final fk = muK * normal;
  final fNet = px - fk;
  final a = fNet / m;

  return InclineResult(
    moves: true,
    usesDynamic: true,
    weight: weight,
    px: px,
    py: py,
    normal: normal,
    fsMax: fsMax,
    friction: fk,
    fNet: fNet,
    a: a,
  );
}

String buildInclineSteps({
  required double m,
  required double angleDeg,
  required double muS,
  required double muK,
  required double g,
  required InclineResult r,
}) {
  final sb = StringBuffer();
  sb.writeln('Datos:');
  sb.writeln('  m = ${m.toStringAsFixed(2)} kg');
  sb.writeln('  θ = ${angleDeg.toStringAsFixed(2)}°');
  sb.writeln('  μₑ = ${muS.toStringAsFixed(3)}');
  sb.writeln('  μd = ${muK.toStringAsFixed(3)}');
  sb.writeln('  g = ${g.toStringAsFixed(2)} m/s²');
  sb.writeln();
  sb.writeln('Cálculos:');
  sb.writeln('  P = m·g = ${r.weight.toStringAsFixed(2)} N');
  sb.writeln('  Pₓ = P·senθ = ${r.px.toStringAsFixed(2)} N');
  sb.writeln('  Pᵧ = P·cosθ = ${r.py.toStringAsFixed(2)} N');
  sb.writeln('  N = Pᵧ = ${r.normal.toStringAsFixed(2)} N');
  sb.writeln('  Fᵣₑmax = μₑ·N = ${r.fsMax.toStringAsFixed(2)} N');
  sb.writeln();

  if (!r.moves) {
    sb.writeln('Como |Pₓ| ≤ Fᵣₑmax, el bloque puede permanecer en reposo.');
    sb.writeln('Rozamiento estático (módulo) = |Pₓ|.');
    sb.writeln('a = 0');
  } else {
    sb.writeln('Como |Pₓ| > Fᵣₑmax, el bloque se desliza.');
    sb.writeln('Rozamiento dinámico: Fᵣd = μd·N = ${r.friction.toStringAsFixed(2)} N');
    sb.writeln('ΣFₓ = Pₓ − Fᵣd = ${r.fNet.toStringAsFixed(2)} N');
    sb.writeln('a = ΣFₓ / m = ${r.a.toStringAsFixed(3)} m/s²');
  }

  return sb.toString();
}
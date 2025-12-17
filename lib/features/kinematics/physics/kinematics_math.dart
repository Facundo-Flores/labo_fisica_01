import '../presentation/kinematics_state.dart';

List<double> positionMRU({
  required double x0,
  required double v,
  required double tFinal,
  required int steps,
}) {
  if (steps < 2) return [x0];
  return List.generate(steps, (i) {
    final t = tFinal * i / (steps - 1);
    return x0 + v * t;
  });
}

List<double> positionMRUV({
  required double x0,
  required double v0,
  required double a,
  required double tFinal,
  required int steps,
}) {
  if (steps < 2) return [x0];
  return List.generate(steps, (i) {
    final t = tFinal * i / (steps - 1);
    return x0 + v0 * t + 0.5 * a * t * t;
  });
}

List<double> velocityMRU({required double v, required int steps}) {
  return List.filled(steps, v);
}

List<double> velocityMRUV({
  required double v0,
  required double a,
  required double tFinal,
  required int steps,
}) {
  if (steps < 2) return [v0];
  return List.generate(steps, (i) {
    final t = tFinal * i / (steps - 1);
    return v0 + a * t;
  });
}

String buildSteps({
  required KinematicsMode mode,
  required double x0,
  required double v0,
  required double a,
  required double t,
  required double? xFinal,
  required double? vFinal,
}) {
  final sb = StringBuffer();
  sb.writeln('Datos:');
  sb.writeln('  x₀ = ${x0.toStringAsFixed(2)} m');
  sb.writeln('  v₀ = ${v0.toStringAsFixed(2)} m/s');
  sb.writeln('  t  = ${t.toStringAsFixed(2)} s');
  if (mode == KinematicsMode.mruv) {
    sb.writeln('  a  = ${a.toStringAsFixed(2)} m/s²');
  } else {
    sb.writeln('  a  = 0.00 m/s² (MRU)');
  }
  sb.writeln();

  if (mode == KinematicsMode.mru) {
    sb.writeln('MRU: x(t) = x₀ + v·t');
    sb.writeln(
      'x = ${x0.toStringAsFixed(2)} + ${v0.toStringAsFixed(2)}·${t.toStringAsFixed(2)}',
    );
    sb.writeln('x = ${xFinal?.toStringAsFixed(2)} m');
    sb.writeln('v(t) = ${v0.toStringAsFixed(2)} m/s');
  } else {
    sb.writeln('MRUV:');
    sb.writeln('x(t) = x₀ + v₀·t + ½·a·t²');
    sb.writeln('v(t) = v₀ + a·t');
    sb.writeln();
    sb.writeln('x = ${xFinal?.toStringAsFixed(2)} m');
    sb.writeln('v = ${vFinal?.toStringAsFixed(2)} m/s');
  }

  return sb.toString();
}

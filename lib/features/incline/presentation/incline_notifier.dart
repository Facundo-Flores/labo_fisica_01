import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../physics/incline_math.dart';
import 'incline_state.dart';

final inclineProvider =
    NotifierProvider<InclineNotifier, InclineState>(InclineNotifier.new);

class InclineNotifier extends Notifier<InclineState> {
  @override
  InclineState build() => const InclineState();

  void setM(double v) => state = state.copyWith(m: v);
  void setAngle(double v) => state = state.copyWith(angleDeg: v);
  void setMuS(double v) => state = state.copyWith(muS: v);
  void setMuK(double v) => state = state.copyWith(muK: v);
  void setG(double v) => state = state.copyWith(g: v);

  void setError(String msg) => state = state.copyWith(error: msg);

  void clear() => state = const InclineState();

  void calculate() {
    final m = state.m;
    final ang = state.angleDeg;
    final muS = state.muS;
    final muK = state.muK;
    final g = state.g;

    if (m <= 0) return setError('m debe ser > 0');
    if (g <= 0) return setError('g debe ser > 0');
    if (ang <= 0 || ang >= 89.9) return setError('θ debe estar entre 0° y 89.9°');
    if (muS < 0 || muK < 0) return setError('μ no puede ser negativo');

    final r = solveIncline(m: m, angleDeg: ang, muS: muS, muK: muK, g: g);
    final steps = buildInclineSteps(m: m, angleDeg: ang, muS: muS, muK: muK, g: g, r: r);

    state = state.copyWith(
      moves: r.moves,
      usesDynamic: r.usesDynamic,
      weight: r.weight,
      px: r.px,
      py: r.py,
      normal: r.normal,
      fsMax: r.fsMax,
      friction: r.friction,
      fNet: r.fNet,
      a: r.a,
      steps: steps,
      clearError: true,
    );
  }
}

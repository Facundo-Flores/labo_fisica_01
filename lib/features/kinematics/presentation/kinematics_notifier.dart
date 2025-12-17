import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:labo_fisica_01/features/kinematics/presentation/kinematics_state.dart';

import '../physics/kinematics_math.dart';

final kinematicsProvider =
    NotifierProvider<KinematicsNotifier, KinematicsState>(
      KinematicsNotifier.new,
    );

class KinematicsNotifier extends Notifier<KinematicsState> {
  @override
  KinematicsState build() => const KinematicsState();

  void setMode(KinematicsMode mode) {
    state = state.copyWith(mode: mode);
  }

  void setX0(double v) => state = state.copyWith(x0: v);
  void setV0(double v) => state = state.copyWith(v0: v);
  void setA(double v) => state = state.copyWith(a: v);
  void setT(double v) => state = state.copyWith(t: v);

  void clear() {
    state = const KinematicsState();
  }

  void setError(String msg) {
    state = state.copyWith(error: msg);
  }

  void calculate() {
    const steps = 60;

    final x0 = state.x0;
    final v0 = state.v0;
    final t = state.t;
    final isMRUV = state.mode == KinematicsMode.mruv;
    final a = isMRUV ? state.a : 0.0;

    if (t < 0) {
      state = state.copyWith(error: 't debe ser >= 0');
      return;
    }

    final xs = isMRUV
        ? positionMRUV(x0: x0, v0: v0, a: a, tFinal: t, steps: steps)
        : positionMRU(x0: x0, v: v0, tFinal: t, steps: steps);

    final vs = isMRUV
        ? velocityMRUV(v0: v0, a: a, tFinal: t, steps: steps)
        : velocityMRU(v: v0, steps: steps);

    final xf = xs.isEmpty ? null : xs.last;
    final vf = vs.isEmpty ? null : vs.last;

    print('xFinal=${xs.last}, vFinal=${vs.last}');

    final stepsTxt = buildSteps(
      mode: state.mode,
      x0: x0,
      v0: v0,
      a: a,
      t: t,
      xFinal: xf,
      vFinal: vf,
    );

    state = state.copyWith(
      xSeries: xs,
      vSeries: vs,
      xFinal: xf,
      vFinal: vf,
      steps: stepsTxt,
      clearError: true,
    );
  }
}

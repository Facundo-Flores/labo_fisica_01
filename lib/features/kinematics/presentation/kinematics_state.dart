enum KinematicsMode { mru, mruv }

class KinematicsState {
  final KinematicsMode mode;
  final double x0;
  final double v0;
  final double a;
  final double t;

  final double? xFinal;
  final double? vFinal;
  final List<double> xSeries;
  final List<double> vSeries;
  final String steps;
  final String? error;

  const KinematicsState({
    this.mode = KinematicsMode.mru,
    this.x0 = 0,
    this.v0 = 10,
    this.a = 0,
    this.t = 15,
    this.xFinal,
    this.vFinal,
    this.xSeries = const [],
    this.vSeries = const [],
    this.steps = '',
    this.error,
  });

  KinematicsState copyWith({
    KinematicsMode? mode,
    double? x0,
    double? v0,
    double? a,
    double? t,
    double? xFinal,
    double? vFinal,
    List<double>? xSeries,
    List<double>? vSeries,
    String? steps,
    String? error,
    bool clearError = false,
  }) {
    return KinematicsState(
      mode: mode ?? this.mode,
      x0: x0 ?? this.x0,
      v0: v0 ?? this.v0,
      a: a ?? this.a,
      t: t ?? this.t,
      xFinal: xFinal ?? this.xFinal,
      vFinal: vFinal ?? this.vFinal,
      xSeries: xSeries ?? this.xSeries,
      vSeries: vSeries ?? this.vSeries,
      steps: steps ?? this.steps,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

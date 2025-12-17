class InclineState {
  final double m;
  final double angleDeg;
  final double muS;
  final double muK;
  final double g;

  final bool? moves;
  final bool? usesDynamic;
  final double? weight;
  final double? px;
  final double? py;
  final double? normal;
  final double? fsMax;
  final double? friction;
  final double? fNet;
  final double? a;

  final String steps;
  final String? error;

  const InclineState({
    this.m = 10,
    this.angleDeg = 30,
    this.muS = 0.3,
    this.muK = 0.2,
    this.g = 9.8,
    this.moves,
    this.usesDynamic,
    this.weight,
    this.px,
    this.py,
    this.normal,
    this.fsMax,
    this.friction,
    this.fNet,
    this.a,
    this.steps = '',
    this.error,
  });

  InclineState copyWith({
    double? m,
    double? angleDeg,
    double? muS,
    double? muK,
    double? g,
    bool? moves,
    bool? usesDynamic,
    double? weight,
    double? px,
    double? py,
    double? normal,
    double? fsMax,
    double? friction,
    double? fNet,
    double? a,
    String? steps,
    String? error,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return InclineState(
      m: m ?? this.m,
      angleDeg: angleDeg ?? this.angleDeg,
      muS: muS ?? this.muS,
      muK: muK ?? this.muK,
      g: g ?? this.g,
      moves: clearResult ? null : (moves ?? this.moves),
      usesDynamic: clearResult ? null : (usesDynamic ?? this.usesDynamic),
      weight: clearResult ? null : (weight ?? this.weight),
      px: clearResult ? null : (px ?? this.px),
      py: clearResult ? null : (py ?? this.py),
      normal: clearResult ? null : (normal ?? this.normal),
      fsMax: clearResult ? null : (fsMax ?? this.fsMax),
      friction: clearResult ? null : (friction ?? this.friction),
      fNet: clearResult ? null : (fNet ?? this.fNet),
      a: clearResult ? null : (a ?? this.a),
      steps: clearResult ? '' : (steps ?? this.steps),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

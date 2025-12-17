import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'incline_notifier.dart';
import 'incline_dcl_painter.dart';

class InclinePage extends ConsumerStatefulWidget {
  const InclinePage({super.key});

  @override
  ConsumerState<InclinePage> createState() => _InclinePageState();
}

class _InclinePageState extends ConsumerState<InclinePage> {
  late final TextEditingController mCtrl;
  late final TextEditingController angCtrl;
  late final TextEditingController muSCtrl;
  late final TextEditingController muKCtrl;
  late final TextEditingController gCtrl;

  @override
  void initState() {
    super.initState();
    final st = ref.read(inclineProvider);
    mCtrl = TextEditingController(text: st.m.toString());
    angCtrl = TextEditingController(text: st.angleDeg.toString());
    muSCtrl = TextEditingController(text: st.muS.toString());
    muKCtrl = TextEditingController(text: st.muK.toString());
    gCtrl = TextEditingController(text: st.g.toString());
  }

  @override
  void dispose() {
    mCtrl.dispose();
    angCtrl.dispose();
    muSCtrl.dispose();
    muKCtrl.dispose();
    gCtrl.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _calc() {
    final n = ref.read(inclineProvider.notifier);

    final m = _parse(mCtrl);
    final ang = _parse(angCtrl);
    final muS = _parse(muSCtrl);
    final muK = _parse(muKCtrl);
    final g = _parse(gCtrl);

    if (m == null || ang == null || muS == null || muK == null || g == null) {
      n.setError('Revisá los campos (números válidos).');
      return;
    }

    n.setM(m);
    n.setAngle(ang);
    n.setMuS(muS);
    n.setMuK(muK);
    n.setG(g);
    n.calculate();
  }

  void _clear() {
    ref.read(inclineProvider.notifier).clear();
    mCtrl.text = '10';
    angCtrl.text = '30';
    muSCtrl.text = '0.3';
    muKCtrl.text = '0.2';
    gCtrl.text = '9.8';
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(inclineProvider);

    return LayoutBuilder(
      builder: (context, c) {
        final isDesktop = c.maxWidth >= 1000;

        final left = _LeftPanel(
          st: st,
          mCtrl: mCtrl,
          angCtrl: angCtrl,
          muSCtrl: muSCtrl,
          muKCtrl: muKCtrl,
          gCtrl: gCtrl,
          onCalc: _calc,
          onClear: _clear,
        );

        final right = _RightPanel(st: st);

        if (!isDesktop) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              left,
              const SizedBox(height: 12),
              right,
            ],
          );
        }

        // Desktop/Web: dos columnas
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // izquierda
              Expanded(
                flex: 5,
                child: ListView(
                  children: [
                    left,
                    const SizedBox(height: 12),
                    if (st.steps.isNotEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: SelectableText(
                            st.steps,
                            style: const TextStyle(fontFamily: 'monospace'),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // derecha
              Expanded(
                flex: 7,
                child: right,
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _field(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }

  Widget _row(BuildContext context, {required Widget left, required Widget right}) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    if (!isWide) return Column(children: [left, const SizedBox(height: 10), right]);
    return Row(children: [Expanded(child: left), const SizedBox(width: 12), Expanded(child: right)]);
  }
}

class _LeftPanel extends StatelessWidget {
  final dynamic st; // InclineState
  final TextEditingController mCtrl, angCtrl, muSCtrl, muKCtrl, gCtrl;
  final VoidCallback onCalc, onClear;

  const _LeftPanel({
    required this.st,
    required this.mCtrl,
    required this.angCtrl,
    required this.muSCtrl,
    required this.muKCtrl,
    required this.gCtrl,
    required this.onCalc,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row(context, left: _field('m (kg)', mCtrl), right: _field('θ (°)', angCtrl)),
            const SizedBox(height: 10),
            _row(context, left: _field('μ estático', muSCtrl), right: _field('μ dinámico', muKCtrl)),
            const SizedBox(height: 10),
            _row(context, left: _field('g (m/s²)', gCtrl), right: const SizedBox.shrink()),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              children: [
                FilledButton(onPressed: onCalc, child: const Text('Calcular')),
                OutlinedButton(onPressed: onClear, child: const Text('Limpiar')),
              ],
            ),
            if (st.error != null) ...[
              const SizedBox(height: 10),
              Text(
                st.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (st.moves != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(st.moves! ? Icons.check_circle : Icons.info, color: st.moves! ? Colors.green : Colors.blue),
                  const SizedBox(width: 8),
                  Text(st.moves! ? 'Se desliza' : 'No se desliza',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 6),
              Text('a = ${(st.a ?? 0).toStringAsFixed(3)} m/s²'),
              Text('N = ${(st.normal ?? 0).toStringAsFixed(2)} N'),
              Text('Pₓ = ${(st.px ?? 0).toStringAsFixed(2)} N'),
              Text('Froz = ${(st.friction ?? 0).toStringAsFixed(2)} N'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }

  Widget _row(BuildContext context, {required Widget left, required Widget right}) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    if (!isWide) return Column(children: [left, const SizedBox(height: 10), right]);
    return Row(children: [Expanded(child: left), const SizedBox(width: 12), Expanded(child: right)]);
  }
}

class _RightPanel extends StatefulWidget {
  final dynamic st; // InclineState
  const _RightPanel({required this.st});

  @override
  State<_RightPanel> createState() => _RightPanelState();
}

class _RightPanelState extends State<_RightPanel> {
  final TransformationController _tc = TransformationController();

  // Tamaño “virtual” del lienzo (podés ajustarlo)
  static const Size _sceneSize = Size(1100, 800);

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  double _currentScale() {
    return _tc.value.getMaxScaleOnAxis();
  }

  void _setScale(double newScale) {
    final s = _currentScale();
    final clamped = newScale.clamp(0.5, 3.0);

    // Mantener el centro visual: recalculamos alrededor del centro del viewport
    // (modo simple: preserva traslación proporcional)
    final m = _tc.value.clone();
    final tx = m.storage[12];
    final ty = m.storage[13];

    final ratio = clamped / (s == 0 ? 1 : s);

    _tc.value = Matrix4.identity()
      ..translate(tx, ty)
      ..scale(clamped);
    // Nota: este approach es estable y simple. Si querés zoom perfecto “al cursor” lo hacemos después.
  }

  void _zoomIn() => _setScale(_currentScale() * 1.15);
  void _zoomOut() => _setScale(_currentScale() / 1.15);

  void _reset() {
    _tc.value = Matrix4.identity();
  }

  void _center(BoxConstraints c) {
    final scale = _currentScale();

    final viewportW = c.maxWidth;
    final viewportH = c.maxHeight;

    final contentW = _sceneSize.width * scale;
    final contentH = _sceneSize.height * scale;

    final tx = (viewportW - contentW) / 2;
    final ty = (viewportH - contentH) / 2;

    // Como aplicamos translate + scale en ese orden, usamos translate “ya escalado”
    _tc.value = Matrix4.identity()
      ..translate(tx, ty)
      ..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Toolbar
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Zoom -',
                      onPressed: _zoomOut,
                      icon: const Icon(Icons.zoom_out),
                    ),
                    IconButton(
                      tooltip: 'Zoom +',
                      onPressed: _zoomIn,
                      icon: const Icon(Icons.zoom_in),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _center(c),
                      icon: const Icon(Icons.center_focus_strong),
                      label: const Text('Centrar'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                    const Spacer(),
                    // indicador de zoom
                    AnimatedBuilder(
                      animation: _tc,
                      builder: (_, __) {
                        final z = _currentScale();
                        return Text('${(z * 100).round()}%');
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Viewer
                Expanded(
                  child: ClipRect(
                    child: widget.st.moves == null
                        ? const Center(child: Text('Calculá para ver el DCL'))
                        : InteractiveViewer(
                      transformationController: _tc,
                      minScale: 0.5,
                      maxScale: 3.0,
                      boundaryMargin: const EdgeInsets.all(400),
                      constrained: false,
                      child: SizedBox(
                        width: _sceneSize.width,
                        height: _sceneSize.height,
                        child: CustomPaint(
                          painter: InclineDclPainter(widget.st),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
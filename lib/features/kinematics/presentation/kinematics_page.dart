import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/line_chart.dart';
import 'kinematics_notifier.dart';
import 'kinematics_state.dart';

class KinematicsPage extends ConsumerStatefulWidget {
  const KinematicsPage({super.key});

  @override
  ConsumerState<KinematicsPage> createState() => _KinematicsPageState();
}

class _KinematicsPageState extends ConsumerState<KinematicsPage> {
  late final TextEditingController x0Ctrl;
  late final TextEditingController v0Ctrl;
  late final TextEditingController tCtrl;
  late final TextEditingController aCtrl;

  @override
  void initState() {
    super.initState();
    final st = ref.read(kinematicsProvider);
    x0Ctrl = TextEditingController(text: st.x0.toString());
    v0Ctrl = TextEditingController(text: st.v0.toString());
    tCtrl  = TextEditingController(text: st.t.toString());
    aCtrl  = TextEditingController(text: st.a.toString());
  }

  @override
  void dispose() {
    x0Ctrl.dispose();
    v0Ctrl.dispose();
    tCtrl.dispose();
    aCtrl.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController c) {
    final txt = c.text.trim().replaceAll(',', '.');
    return double.tryParse(txt);
  }

  void _syncInputsToStateAndCalculate() {
    final notifier = ref.read(kinematicsProvider.notifier);
    final st = ref.read(kinematicsProvider);

    final x0 = _parse(x0Ctrl);
    final v0 = _parse(v0Ctrl);
    final t  = _parse(tCtrl);
    final a  = _parse(aCtrl);

    if (x0 == null || v0 == null || t == null) {
      notifier.setError('Revisá x₀, v₀ y t (números válidos).');
      return;
    }
    if (t < 0) {
      notifier.setError('t debe ser ≥ 0.');
      return;
    }
    if (st.mode == KinematicsMode.mruv && a == null) {
      notifier.setError('En MRUV, a debe ser un número válido.');
      return;
    }

    notifier.setX0(x0);
    notifier.setV0(v0);
    notifier.setT(t);
    notifier.setA(a ?? 0);
    notifier.calculate();
  }

  void _clearUI() {
    ref.read(kinematicsProvider.notifier).clear();

    // Importante: también limpiar los controllers (si no, ves valores viejos)
    x0Ctrl.text = '0';
    v0Ctrl.text = '10';
    tCtrl.text  = '15';
    aCtrl.text  = '0';
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(kinematicsProvider);
    final notifier = ref.read(kinematicsProvider.notifier);

    // Si el usuario cambia MRU/MRUV, no tocamos números, solo habilitamos "a"
    // (si querés, podemos setear a=0 al pasar a MRU).
    return LayoutBuilder(
      builder: (context, c) {
        final maxW = c.maxWidth >= 900 ? 820.0 : double.infinity;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SegmentedButton<KinematicsMode>(
                          segments: const [
                            ButtonSegment(value: KinematicsMode.mru, label: Text('MRU')),
                            ButtonSegment(value: KinematicsMode.mruv, label: Text('MRUV')),
                          ],
                          selected: {st.mode},
                          onSelectionChanged: (s) {
                            notifier.setMode(s.first);
                            if (s.first == KinematicsMode.mru) {
                              // opcional: forzar a=0 en MRU
                              aCtrl.text = '0';
                              notifier.setA(0);
                            }
                          },
                        ),
                        const SizedBox(height: 12),

                        _row(
                          context,
                          left: _field('x₀ (m)', x0Ctrl),
                          right: _field('v₀ (m/s)', v0Ctrl),
                        ),
                        const SizedBox(height: 10),

                        _row(
                          context,
                          left: _field('t (s)', tCtrl),
                          right: _field(
                            'a (m/s²)',
                            aCtrl,
                            enabled: st.mode == KinematicsMode.mruv,
                          ),
                        ),

                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          children: [
                            FilledButton(
                              onPressed: _syncInputsToStateAndCalculate,
                              child: const Text('Calcular'),
                            ),
                            OutlinedButton(
                              onPressed: _clearUI,
                              child: const Text('Limpiar'),
                            ),
                          ],
                        ),

                        if (st.error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            st.error!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ],

                        if (st.xFinal != null && st.vFinal != null) ...[
                          const SizedBox(height: 14),
                          Text('x(t) = ${st.xFinal!.toStringAsFixed(2)} m',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text('v(t) = ${st.vFinal!.toStringAsFixed(2)} m/s',
                              style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                if (st.xSeries.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: LineChart(values: st.xSeries, label: 'x(t)'),
                    ),
                  ),

                if (st.vSeries.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: LineChart(values: st.vSeries, label: 'v(t)'),
                    ),
                  ),
                ],

                if (st.steps.isNotEmpty) ...[
                  const SizedBox(height: 12),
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool enabled = true}) {
    return TextField(
      controller: ctrl,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _row(BuildContext context, {required Widget left, required Widget right}) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    if (!isWide) return Column(children: [left, const SizedBox(height: 10), right]);
    return Row(children: [Expanded(child: left), const SizedBox(width: 12), Expanded(child: right)]);
  }
}

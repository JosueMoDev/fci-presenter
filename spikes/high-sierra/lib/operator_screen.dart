import 'dart:async';

import 'package:high_sierra_spike/bridge.dart';
import 'package:material_ui/material_ui.dart';

const _lines = [
  'Línea uno de la prueba',
  'El niño canta con el corazón',
  '¿Se leen bien la ñ y los acentos?',
  'Una línea bastante más larga, para comprobar que el texto se ajusta',
  '¡Última línea de la prueba!',
];

class OperatorScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<OperatorScreen> createState() => _OperatorScreenState();
}

class _OperatorScreenState extends State<OperatorScreen> {
  final List<num> _latencies = [];
  List<Message> _displays = const [];
  Message _environment = const {};
  Message? _measured;
  Message? _ready;
  int? _selected;
  bool _isMeasuring = false;

  @override
  void initState() {
    super.initState();
    listenMessages(_receive);
    unawaited(_refresh());
  }

  void _receive(Message message) {
    setState(() {
      switch (message) {
        case {'type': 'ready'}:
          _ready = message;
        case {'type': 'shown', 'latency': final num latency}:
          _latencies.add(latency);
        case {'type': 'measured'}:
          _measured = message;
          _isMeasuring = false;
      }
    });
    if (message['type'] != 'shown') unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final displays = await requestShell('displays');
    final environment = await requestShell('environment');
    if (!mounted) return;
    setState(() {
      if (displays is List) _displays = displays.whereType<Message>().toList();
      if (environment is Message) _environment = environment;
    });
  }

  Future<void> _open(Message display) async {
    setState(() {
      _ready = null;
      _measured = null;
      _isMeasuring = false;
      _latencies.clear();
    });
    await requestShell('openOutput', '${display['id']}');
  }

  Future<void> _close() async {
    await requestShell('closeOutput');
    setState(() {
      _ready = null;
      _isMeasuring = false;
    });
  }

  void _project(int index) {
    setState(() => _selected = index);
    sendMessage({
      'type': 'line',
      'text': _lines[index],
      'sentAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void _measure() {
    setState(() => _isMeasuring = true);
    sendMessage({'type': 'measure'});
  }

  @override
  Widget build(BuildContext context) {
    final isReady = _ready != null;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const _Heading('1. Abre la salida'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final display in _displays)
                FilledButton(
                  onPressed: () => _open(display),
                  child: Text(_describe(display)),
                ),
              OutlinedButton(
                onPressed: _refresh,
                child: const Text('Buscar pantallas'),
              ),
              OutlinedButton(
                onPressed: isReady ? _close : null,
                child: const Text('Cerrar salida'),
              ),
            ],
          ),
          const _Heading('2. Haz clic en cada línea'),
          for (final (index, line) in _lines.indexed)
            ListTile(
              title: Text(line),
              selected: _selected == index,
              enabled: isReady,
              onTap: () => _project(index),
            ),
          const _Heading('3. Mide la fluidez'),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: isReady
                    ? () => sendMessage({'type': 'background'})
                    : null,
                child: const Text('Cambiar fondo'),
              ),
              FilledButton(
                onPressed: isReady && !_isMeasuring ? _measure : null,
                child: Text(_isMeasuring ? 'Midiendo…' : 'Medir 10 segundos'),
              ),
            ],
          ),
          const _Heading('4. Envía una foto de estos resultados'),
          SelectableText(_results(), style: const TextStyle(height: 1.6)),
        ],
      ),
    );
  }

  String _describe(Message display) {
    final primary = display['isPrimary'] == true ? ' (principal)' : '';
    return '${display['label']}$primary · '
        '${display['width']}×${display['height']} · ${display['hertz']} Hz';
  }

  String _results() {
    final sorted = [..._latencies]..sort();
    final latency = sorted.isEmpty
        ? 'sin datos'
        : 'mediana ${sorted[sorted.length ~/ 2]} ms, '
              'peor ${sorted.last} ms, ${sorted.length} clics';
    final fluidity = switch (_measured) {
      {
        'fps': final num fps,
        'worst': final num worst,
        'slow': final num slow,
        'frames': final num frames,
      } =>
        '${fps.toStringAsFixed(1)} cuadros por segundo, '
            'peor cuadro ${worst.toStringAsFixed(0)} ms, '
            '$slow lentos de $frames',
      _ => 'sin datos',
    };
    final output = switch (_ready) {
      {'width': final num width, 'height': final num height} =>
        '${width.round()}×${height.round()} píxeles',
      _ => 'cerrada',
    };
    return 'macOS ${_environment['macos']} · '
        'Chromium ${_environment['chromium']}\n'
        'Gráficos: composición ${_environment['compositing']}, '
        'WebGL ${_environment['webgl']}\n'
        'Salida: $output\n'
        'Del clic a la pantalla: $latency\n'
        'Fluidez: $fluidity\n'
        'Intentos de usar internet: ${_environment['blockedRequests']}';
  }
}

class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

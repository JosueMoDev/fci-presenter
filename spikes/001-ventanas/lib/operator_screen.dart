import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:windows_spike/spike_controller.dart';

class OperatorScreen extends StatefulWidget {
  const new({required this.controller, super.key});

  final SpikeController controller;

  @override
  State<OperatorScreen> createState() => _OperatorScreenState();
}

class _OperatorScreenState extends State<OperatorScreen> {
  int _keyPresses = 0;

  SpikeController get _controller => widget.controller;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    setState(() => _keyPresses++);
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _controller.move(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _controller.move(-1);
      return KeyEventResult.handled;
    }
    final lineNumber = int.tryParse(event.character ?? '');
    if (lineNumber != null) {
      _controller.projectLineNumber(lineNumber);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: ListenableBuilder(
          listenable: Listenable.merge([_controller, _controller.live]),
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Pantallas', style: Theme.of(context).textTheme.titleLarge),
              for (final display in _controller.displays) _displayTile(display),
              const Divider(),
              Text(
                'Clic en una línea, su número en el teclado, o flechas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final (index, line) in sampleLines.indexed)
                ListTile(
                  leading: Text('${index + 1}'),
                  title: Text(line),
                  selected: _controller.live.value == index,
                  selectedTileColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  onTap: () => _controller.project(index),
                ),
              const Divider(),
              Text('Teclas recibidas: $_keyPresses'),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: _controller.busy
                      ? null
                      : () => unawaited(_controller.measureLatency()),
                  child: const Text('Medir 100 cambios (CA-04)'),
                ),
              ),
              const SizedBox(height: 12),
              SelectableText(_controller.report),
            ],
          ),
        ),
      ),
    );
  }

  Widget _displayTile(OutputDisplay display) {
    final isOpen = _controller.isOpen(display.id);
    final kind = display.hasOperator
        ? 'pantalla del operador: se abre como ventana pequeña'
        : 'pantalla completa';
    return ListTile(
      title: Text(display.name),
      subtitle: Text('${display.width} × ${display.height} · $kind'),
      trailing: Wrap(
        spacing: 8,
        children: [
          OutlinedButton(
            onPressed: _controller.busy
                ? null
                : () => unawaited(_controller.measureMemory(display.id)),
            child: const Text('50 ciclos (CA-09)'),
          ),
          FilledButton(
            onPressed: _controller.busy
                ? null
                : () => unawaited(_controller.toggle(display.id)),
            child: Text(isOpen ? 'Cerrar salida' : 'Abrir salida'),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/command_activators.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/editor/line_preview.dart';

class ContentEditor extends StatefulWidget {
  const new({
    required this.heading,
    required this.textLabel,
    required this.textController,
    required this.controllers,
    required this.onSave,
    this.details = const [],
    super.key,
  });

  final String heading;
  final List<Widget> details;
  final String textLabel;
  final TextEditingController textController;
  final List<TextEditingController> controllers;
  final Future<String?> Function() onSave;

  @override
  State<ContentEditor> createState() => _ContentEditorState();
}

class _ContentEditorState extends State<ContentEditor> {
  static const _size = Size(960, 680);

  List<String> _initialTexts = const [];
  String? _error;
  bool _isSaving = false;
  bool _isAskingToDiscard = false;

  List<String> get _texts => [
    for (final controller in widget.controllers) controller.text,
  ];

  bool get _hasChanges => _initialTexts.join('\u0000') != _texts.join('\u0000');

  @override
  void initState() {
    super.initState();
    _initialTexts = _texts;
  }

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: context.palette.panel,
    child: CallbackShortcuts(
      bindings: {
        for (final activator in commandActivators(LogicalKeyboardKey.keyS))
          activator: _saveOnce,
        const SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false):
            _escape,
      },
      child: FocusScope(
        autofocus: true,
        child: ConstrainedBox(
          constraints: BoxConstraints.loose(_size),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Spacing.medium,
              children: [
                Text(
                  widget.heading,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Spacing.medium,
                    children: [
                      Expanded(flex: 3, child: _form()),
                      Expanded(
                        flex: 2,
                        child: LinePreview(controller: widget.textController),
                      ),
                    ],
                  ),
                ),
                _footer(),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _form() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Spacing.medium,
    children: [
      ...widget.details,
      Expanded(
        child: TextField(
          key: const ValueKey('editor-text'),
          autofocus: widget.details.isEmpty,
          controller: widget.textController,
          expands: true,
          maxLines: null,
          textAlignVertical: TextAlignVertical.top,
          decoration: InputDecoration(
            labelText: widget.textLabel,
            alignLabelWithHint: true,
            hintText: 'Deja un espacio en blanco para separar cada línea',
          ),
        ),
      ),
    ],
  );

  Widget _footer() {
    final message = _isAskingToDiscard
        ? 'Hay cambios sin guardar.'
        : _error ?? '';
    return Row(
      spacing: Spacing.small,
      children: [
        Expanded(
          child: Text(message, style: TextStyle(color: context.palette.accent)),
        ),
        if (_isAskingToDiscard) ...[
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Descartar cambios'),
          ),
          FilledButton(
            onPressed: () => setState(() => _isAskingToDiscard = false),
            child: const Text('Seguir editando'),
          ),
        ] else ...[
          OutlinedButton(
            onPressed: _isSaving ? null : _cancel,
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: const Text('Guardar'),
          ),
        ],
      ],
    );
  }

  void _saveOnce() {
    if (!_isSaving) unawaited(_save());
  }

  void _escape() {
    if (_isSaving) return;
    if (!_isAskingToDiscard) return _cancel();
    setState(() => _isAskingToDiscard = false);
  }

  void _cancel() {
    if (_hasChanges) {
      setState(() => _isAskingToDiscard = true);
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _isAskingToDiscard = false;
      _error = null;
    });
    final error = await widget.onSave();
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSaving = false;
      _error = error;
    });
  }
}

String saveFailureMessage(SaveFailure failure, {required String missingText}) =>
    switch (failure) {
      SaveFailure.missingTitle => 'Escribe el título.',
      SaveFailure.missingText => missingText,
      SaveFailure.storage => 'No se pudo guardar. Intenta de nuevo.',
    };

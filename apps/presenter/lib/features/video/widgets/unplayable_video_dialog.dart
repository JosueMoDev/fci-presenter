import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/features/files/file_import_notifier.dart';

Future<void> askAboutVideo(
  BuildContext context,
  WidgetRef ref,
  UnplayableVideo video,
) async {
  final imports = ref.read(fileImportProvider.notifier);
  final wantsToConvert = await showDialog<bool>(
    context: context,
    builder: (_) => UnplayableVideoDialog(video: video),
  );
  await (wantsToConvert ?? false
      ? imports.convert(video)
      : imports.discard(video));
}

class UnplayableVideoDialog extends StatelessWidget {
  const new({required this.video, super.key});

  static const double _width = 420;

  final UnplayableVideo video;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: context.palette.panel,
    title: Text('No se puede abrir "${video.name}"'),
    content: SizedBox(
      width: _width,
      child: Text(
        video.canConvert
            ? 'Esta computadora no lo reproduce como está. Se puede convertir '
                  'mientras sigues trabajando. El original no cambia.'
            : 'Está dañado, o esta computadora no reproduce ese formato. '
                  'No se agregó.',
      ),
    ),
    actions: [
      OutlinedButton(
        autofocus: true,
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('OK'),
      ),
      if (video.canConvert)
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Convertir para reproducir'),
        ),
    ],
  );
}

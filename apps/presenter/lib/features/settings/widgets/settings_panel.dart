import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/assets/widgets/asset_folder_picker.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/settings/apply_settings.dart';
import 'package:presenter/features/settings/settings_notifier.dart';
import 'package:presenter/features/settings/widgets/appearance_picker.dart';
import 'package:presenter/features/settings/widgets/default_version_picker.dart';
import 'package:presenter/features/settings/widgets/theme_options.dart';
import 'package:presenter/features/settings/widgets/theme_sample.dart';

class SettingsPanel extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends ConsumerState<SettingsPanel> {
  late AppSettings _draft = ref.read(settingsProvider);

  @override
  Widget build(BuildContext context) {
    final applied = ref.watch(settingsProvider);
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            primary: false,
            padding: const EdgeInsets.all(Spacing.medium),
            children: [
              Text('Biblia', style: titleStyle),
              const SizedBox(height: Spacing.medium),
              DefaultVersionPicker(
                chosenId: _draft.versionId,
                onChoose: (id) =>
                    _change(_draft.copyWith(defaultVersionId: id)),
              ),
              const SizedBox(height: Spacing.medium),
              const Divider(),
              const SizedBox(height: Spacing.medium),
              Text('Tema de proyección', style: titleStyle),
              const SizedBox(height: Spacing.medium),
              ThemeSample(theme: _draft.theme),
              const SizedBox(height: Spacing.medium),
              ThemeOptions(
                theme: _draft.theme,
                onChanged: (theme) => _change(_draft.copyWith(theme: theme)),
              ),
              const SizedBox(height: Spacing.medium),
              const Divider(),
              const SizedBox(height: Spacing.medium),
              Text('Apariencia', style: titleStyle),
              const SizedBox(height: Spacing.medium),
              AppearancePicker(
                chosen: _draft.appearance,
                onChoose: (appearance) =>
                    _change(_draft.copyWith(appearance: appearance)),
              ),
              const SizedBox(height: Spacing.medium),
              const Divider(),
              const SizedBox(height: Spacing.medium),
              Text('Carpeta de imágenes', style: titleStyle),
              const SizedBox(height: Spacing.medium),
              AssetFolderPicker(
                location: _draft.assetLocation,
                isApplied: _draft.assetLocation == applied.assetLocation,
                onChoose: (location) =>
                    _change(_draft.copyWith(assetLocation: location)),
              ),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: Spacing.small,
            children: [
              TextButton(
                onPressed: _isSame(_draft, const AppSettings())
                    ? null
                    : () => _change(const AppSettings()),
                child: const Text('Restablecer'),
              ),
              FilledButton(
                onPressed: _isSame(_draft, applied) ? null : _apply,
                child: const Text('Aplicar'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _isSame(AppSettings one, AppSettings other) =>
      one.versionId == other.versionId &&
      one.theme == other.theme &&
      one.assetLocation == other.assetLocation &&
      one.appearance == other.appearance;

  void _change(AppSettings draft) => setState(() => _draft = draft);

  Future<void> _apply() async {
    final next = _draft;
    final previous = ref.read(settingsProvider);
    final bible = ref.read(bibleProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final message = await applySettings(context, ref, next);
    if (!mounted) return;
    if (next.versionId != previous.versionId &&
        ref.read(settingsProvider).versionId == next.versionId) {
      unawaited(bible.readIn(next.versionId));
    }
    if (message == null) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

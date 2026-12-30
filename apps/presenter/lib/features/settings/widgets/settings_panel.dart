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
import 'package:presenter/features/settings/widgets/two_columns.dart';

class SettingsPanel extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends ConsumerState<SettingsPanel> {
  static const double _sidePadding = 22;
  static const double _topPadding = 12;
  static const double _footerPadding = 11;
  static const double _titleGap = 10;
  static const _titleStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  late AppSettings _draft = ref.read(settingsProvider);

  @override
  Widget build(BuildContext context) {
    final applied = ref.watch(settingsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            primary: false,
            padding: const EdgeInsets.symmetric(
              horizontal: _sidePadding,
              vertical: _topPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: TwoColumns.rowGap,
              children: [
                _section(
                  'Tema de proyección',
                  ThemeOptions(
                    theme: _draft.theme,
                    onChanged: (theme) =>
                        _change(_draft.copyWith(theme: theme)),
                  ),
                ),
                const Divider(),
                TwoColumns(
                  left: _section(
                    'Biblia',
                    DefaultVersionPicker(
                      chosenId: _draft.versionId,
                      onChoose: (id) =>
                          _change(_draft.copyWith(defaultVersionId: id)),
                    ),
                  ),
                  right: _section(
                    'Apariencia',
                    AppearancePicker(
                      chosen: _draft.appearance,
                      onChoose: (appearance) =>
                          _change(_draft.copyWith(appearance: appearance)),
                    ),
                  ),
                ),
                AssetFolderPicker(
                  location: _draft.assetLocation,
                  isApplied: _draft.assetLocation == applied.assetLocation,
                  onChoose: (location) =>
                      _change(_draft.copyWith(assetLocation: location)),
                ),
              ],
            ),
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _sidePadding,
            vertical: _footerPadding,
          ),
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

  Widget _section(String title, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _titleGap,
    children: [
      Text(title, style: _titleStyle),
      child,
    ],
  );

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

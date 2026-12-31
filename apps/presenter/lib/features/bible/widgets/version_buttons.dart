import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/features/bible/bible_notifier.dart';
import 'package:presenter/features/bible/use_bible_version.dart';
import 'package:presenter/features/bible/widgets/version_choices.dart';

class VersionButtons extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (versions, current) = ref.watch(
      bibleProvider.select((state) => (state.versions, state.version)),
    );
    return VersionChoices(
      versions: versions,
      current: current,
      onChoose: (version) => unawaited(useBibleVersion(context, ref, version)),
    );
  }
}

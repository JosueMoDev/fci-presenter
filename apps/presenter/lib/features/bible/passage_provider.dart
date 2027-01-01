import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/bible/bible_providers.dart';
import 'package:presenter/features/bible/load_passage.dart';

final FutureProviderFamily<Result<ProjectableContent, BibleFailure>, VerseId>
passageProvider = FutureProvider.autoDispose.family(
  (ref, id) => loadPassage(ref.watch(bibleSourceProvider), id),
);

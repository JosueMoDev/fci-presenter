import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:presenter/features/library/library_section.dart';

final NotifierProviderFamily<LibraryQueryNotifier, String, LibrarySection>
libraryQueryProvider = NotifierProvider.family(LibraryQueryNotifier.new);

class LibraryQueryNotifier extends Notifier<String> {
  new(this.section);

  final LibrarySection section;

  @override
  String build() => '';

  void search(String query) {
    if (query == state) return;
    state = query;
  }
}

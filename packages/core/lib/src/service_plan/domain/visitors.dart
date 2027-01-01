import 'package:core/src/projection/domain/content_origin.dart';
import 'package:core/src/projection/domain/fragment.dart';
import 'package:core/src/projection/domain/fragment_layout.dart';
import 'package:core/src/projection/domain/projectable_content.dart';
import 'package:core/src/projection/domain/slide_interval.dart';
import 'package:core/src/service_plan/domain/listed_texts.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'visitors.freezed.dart';

@freezed
abstract class Visitors with _$Visitors {
  const factory({
    @Default(Visitors.defaultMessage) String message,
    @Default(<String>[]) List<String> names,
    @Default(true) bool passesAlone,
  }) = _Visitors;

  const new _();

  static const defaultMessage = '¡Bienvenidos!';
  static const origin = ContentOrigin(module: 'service', id: 'visitors');
  static const maxOneByOne = 9;
  static const maxNamesTogether = 3;

  SlideInterval? get interval => passesAlone ? SlideInterval.three : null;

  int get pageCount => _pages.length;

  Visitors withNamesFrom(String written) => written
      .replaceAll(RegExp('[,;]'), '\n')
      .split('\n')
      .expand(listedTextsIn)
      .fold(this, (visitors, name) => visitors._with(name));

  Visitors withName(int index, String written) {
    final name = _tidy(written);
    final others = [...names]..removeAt(index);
    if (name.isEmpty || _isIn(others, name)) return this;
    return copyWith(names: others..insert(index, name));
  }

  Visitors withoutName(int index) =>
      copyWith(names: [...names]..removeAt(index));

  ProjectableContent toProjectable() => ProjectableContent(
    origin: origin,
    title: 'Bienvenidas y listas',
    interval: interval,
    fragments: [
      for (final (index, shown) in _pages.indexed)
        Fragment(
          id: 'visitors-$index',
          text: message.trim(),
          names: shown,
          layout: FragmentLayout.visitors,
        ),
    ],
  );

  List<List<String>> get _pages => [
    if (names.isNotEmpty) ...[..._sharedOut, const []],
  ];

  List<List<String>> get _sharedOut {
    final most = names.length > maxOneByOne ? maxNamesTogether : 1;
    final count = (names.length / most).ceil();
    return [
      for (var page = 0; page < count; page++)
        names.sublist(
          names.length * page ~/ count,
          names.length * (page + 1) ~/ count,
        ),
    ];
  }

  Visitors _with(String written) {
    final name = _tidy(written);
    return name.isEmpty || _isIn(names, name)
        ? this
        : copyWith(names: [...names, name]);
  }

  static String _tidy(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), ' ');

  static bool _isIn(List<String> names, String name) =>
      names.any((it) => it.toLowerCase() == name.toLowerCase());
}

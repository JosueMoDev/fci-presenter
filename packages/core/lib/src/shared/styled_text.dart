import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'styled_text.freezed.dart';

enum TextFormat { bold, italic, highlight }

typedef TextRun = ({String text, Set<TextFormat> formats});

@Freezed(fromJson: false, toJson: false)
abstract class TextMark with _$TextMark {
  const factory({
    required TextFormat format,
    required int start,
    required int end,
  }) = _TextMark;
}

@Freezed(fromJson: false, toJson: false)
abstract class StyledText with _$StyledText {
  const factory(String text, {@Default(<TextMark>[]) List<TextMark> marks}) =
      _StyledText;

  const new _();

  factory fromJson(Object? json) => switch (json) {
    {'text': final String text} => StyledText(
      text,
      marks: marksFromJson(json['marks'], text.length),
    ),
    _ => const StyledText(''),
  };

  static List<TextMark> marksFromJson(Object? json, int length) => [
    if (json case final List<Object?> marks)
      for (final mark in marks)
        if (mark
            case {
              'format': final String name,
              'start': final int start,
              'end': final int end,
            }
            when start >= 0 && start < end && end <= length)
          if (TextFormat.values.asNameMap()[name] case final format?)
            TextMark(format: format, start: start, end: end),
  ];

  static List<Object?> marksToJson(List<TextMark> marks) => [
    for (final mark in marks)
      {'format': mark.format.name, 'start': mark.start, 'end': mark.end},
  ];

  Map<String, Object?> toJson() => {
    'text': text,
    if (marks.isNotEmpty) 'marks': marksToJson(marks),
  };

  bool get isBlank => text.trim().isEmpty;

  StyledText get trimmed {
    final start = text.length - text.trimLeft().length;
    return isBlank
        ? const StyledText('')
        : part(start, start + text.trim().length);
  }

  List<TextRun> get runs {
    final formats = _formats;
    final runs = <TextRun>[];
    var start = 0;
    for (var index = 1; index <= text.length; index++) {
      if (index < text.length && _areSame(formats[index], formats[start])) {
        continue;
      }
      runs.add((text: text.substring(start, index), formats: formats[start]));
      start = index;
    }
    return runs;
  }

  Set<TextFormat> formatsIn(int start, int end) {
    if (text.isEmpty) return const {};
    final formats = _formats;
    if (start == end) return formats[start == 0 ? 0 : start - 1];
    return formats
        .sublist(start, end)
        .reduce((all, next) => all.intersection(next));
  }

  StyledText toggled(TextFormat format, int start, int end) {
    final isOn = formatsIn(start, end).contains(format);
    return _styled(text, [
      for (final (index, formats) in _formats.indexed)
        if (index < start || index >= end)
          formats
        else if (isOn)
          formats.difference({format})
        else
          {...formats, format},
    ]);
  }

  StyledText edited(String written, {int? caret, Set<TextFormat>? typing}) {
    final kept = _keptAtEnd(written, caret);
    final most = min(text.length, written.length) - kept;
    var start = 0;
    while (start < most && written[start] == text[start]) {
      start++;
    }
    final formats = _formats;
    final added = typing ?? (start == 0 ? const {} : formats[start - 1]);
    return _styled(written, [
      ...formats.take(start),
      for (var index = start; index < written.length - kept; index++) added,
      ...formats.skip(text.length - kept),
    ]);
  }

  int _keptAtEnd(String written, int? caret) {
    final afterCaret = written.length - (caret ?? -1);
    if (caret != null &&
        caret >= 0 &&
        afterCaret >= 0 &&
        afterCaret <= text.length &&
        written.substring(caret) == text.substring(text.length - afterCaret)) {
      return afterCaret;
    }
    var kept = 0;
    while (kept < min(text.length, written.length) &&
        written[written.length - 1 - kept] == text[text.length - 1 - kept]) {
      kept++;
    }
    return kept;
  }

  StyledText part(int start, [int? end]) =>
      _styled(text.substring(start, end), _formats.sublist(start, end));

  StyledText joinedWith(StyledText other) =>
      _styled('$text${other.text}', [..._formats, ...other._formats]);

  List<Set<TextFormat>> get _formats => [
    for (var index = 0; index < text.length; index++)
      {
        for (final mark in marks)
          if (index >= mark.start && index < mark.end) mark.format,
      },
  ];

  static bool _areSame(Set<TextFormat> one, Set<TextFormat> other) =>
      one.length == other.length && one.containsAll(other);
}

StyledText _styled(String text, List<Set<TextFormat>> formats) => StyledText(
  text,
  marks: [for (final format in TextFormat.values) ..._marksOf(format, formats)],
);

Iterable<TextMark> _marksOf(
  TextFormat format,
  List<Set<TextFormat>> formats,
) sync* {
  int? start;
  for (var index = 0; index <= formats.length; index++) {
    final isOn = index < formats.length && formats[index].contains(format);
    if (isOn) {
      start ??= index;
    } else if (start != null) {
      yield TextMark(format: format, start: start, end: index);
      start = null;
    }
  }
}

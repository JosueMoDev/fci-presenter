import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/output_style.dart';
import 'package:presenter/output/styled_span.dart';

class StyledController extends TextEditingController {
  new(this._styled) : super(text: _styled.text);

  static const _highlightOnLight = Color(0xFF9A5200);

  StyledText _styled;
  Set<TextFormat>? _typing;

  StyledText get styled => _styled;

  Set<TextFormat> get formats {
    if (!selection.isValid) return const {};
    return _typing ?? _styled.formatsIn(selection.start, selection.end);
  }

  @override
  set value(TextEditingValue next) {
    if (next.text != text) {
      _styled = _styled.edited(
        next.text,
        caret: next.selection.isCollapsed ? next.selection.baseOffset : null,
        typing: formats,
      );
      _typing = null;
    } else if (next.selection != selection) {
      _typing = null;
    }
    super.value = next;
  }

  void toggle(TextFormat format) {
    if (!selection.isValid) return;
    if (selection.isCollapsed) {
      final current = formats;
      _typing = current.contains(format)
          ? current.difference({format})
          : {...current, format};
    } else {
      _styled = _styled.toggled(format, selection.start, selection.end);
    }
    notifyListeners();
  }

  void show(StyledText styled) {
    _styled = styled;
    _typing = null;
    super.value = TextEditingValue(
      text: styled.text,
      selection: TextSelection.collapsed(offset: styled.text.length),
    );
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    required bool withComposing,
    TextStyle? style,
  }) => styledSpan(
    _styled,
    style ?? const TextStyle(),
    highlight: Theme.of(context).brightness == Brightness.dark
        ? OutputStyle.warmLine
        : _highlightOnLight,
  );
}

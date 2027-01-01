import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/service_plan/choose_passage.dart';

class BibleSearchButton extends StatefulWidget {
  const new({
    required this.confirmLabel,
    required this.onChosen,
    this.shortLabel,
    super.key,
  });

  final String confirmLabel;
  final ValueChanged<ProjectableContent> onChosen;
  final String? shortLabel;

  @override
  State<BibleSearchButton> createState() => _BibleSearchButtonState();
}

class _BibleSearchButtonState extends State<BibleSearchButton> {
  static const double _height = 48;

  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shortLabel = widget.shortLabel;
    if (shortLabel != null) {
      return OutlinedButton(
        focusNode: _focus,
        onPressed: _choose,
        child: Text(shortLabel),
      );
    }
    return OutlinedButton.icon(
      focusNode: _focus,
      onPressed: _choose,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(_height),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
        foregroundColor: context.palette.mutedText,
        side: BorderSide(color: context.palette.fieldBorder),
      ),
      icon: const LineIcon(LineIcons.search, size: 20),
      label: const Text('Buscar en la Biblia'),
    );
  }

  Future<void> _choose() async {
    await choosePassage(
      context,
      confirmLabel: widget.confirmLabel,
      onChosen: widget.onChosen,
    );
    if (mounted) _focus.requestFocus();
  }
}

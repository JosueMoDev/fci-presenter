import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_palette.dart';
import 'package:presenter/design_system/line_icon.dart';
import 'package:presenter/design_system/line_icons.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/design_system/tall_controls.dart';

class PreacherTitleMenu extends StatefulWidget {
  const new({required this.selected, required this.onSelect, super.key});

  static const double width = 118;

  final PreacherTitle? selected;
  final ValueChanged<PreacherTitle> onSelect;

  @override
  State<PreacherTitleMenu> createState() => _PreacherTitleMenuState();
}

class _PreacherTitleMenuState extends State<PreacherTitleMenu> {
  static const double _menuWidth = 202;
  static const double _itemHeight = 42;
  static const double _radius = 12;
  static const _corner = Radius.circular(Spacing.controlRadius - 1);

  final _menu = MenuController();
  final _button = FocusNode();
  final Map<PreacherTitle, FocusNode> _items = {
    for (final title in PreacherTitle.values) title: FocusNode(),
  };

  @override
  void dispose() {
    _button.dispose();
    for (final item in _items.values) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MenuAnchor(
    controller: _menu,
    childFocusNode: _button,
    onOpen: _focusSelected,
    onClose: () => setState(() {}),
    alignmentOffset: const Offset(0, 6),
    style: MenuStyle(
      backgroundColor: WidgetStatePropertyAll(context.palette.raised),
      padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: BorderSide(color: context.palette.fieldBorder),
        ),
      ),
    ),
    menuChildren: [for (final title in PreacherTitle.values) _item(title)],
    builder: (_, _, _) => _opener(),
  );

  void _focusSelected() {
    setState(() {});
    final selected = widget.selected ?? PreacherTitle.values.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _items[selected]?.requestFocus();
    });
  }

  Widget _opener() {
    final label = widget.selected?.label ?? 'Trato';
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: 'Trato',
        value: label,
        button: true,
        expanded: _menu.isOpen,
        excludeSemantics: true,
        onTap: _toggle,
        child: Material(
          color: _menu.isOpen ? context.palette.border : Colors.transparent,
          borderRadius: const BorderRadius.horizontal(left: _corner),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('preacher-title'),
            focusNode: _button,
            mouseCursor: SystemMouseCursors.click,
            onTap: _toggle,
            child: Container(
              width: PreacherTitleMenu.width,
              height: Spacing.tallControlHeight - 2,
              padding: const EdgeInsets.only(left: 12, right: 10),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: context.palette.border),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TallControls.fieldStyle.copyWith(
                        color: widget.selected == null
                            ? context.palette.mutedText
                            : context.palette.text,
                      ),
                    ),
                  ),
                  const LineIcon(LineIcons.down, size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(PreacherTitle title) {
    final isSelected = title == widget.selected;
    return Semantics(
      selected: isSelected,
      child: MenuItemButton(
        key: ValueKey('preacher-title-${title.name}'),
        focusNode: _items[title],
        style: MenuItemButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          fixedSize: const Size(_menuWidth - 14, _itemHeight),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          foregroundColor: isSelected
              ? context.palette.accent
              : context.palette.text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Spacing.small),
          ),
        ),
        trailingIcon: isSelected
            ? LineIcon(LineIcons.check, size: 18, color: context.palette.accent)
            : null,
        onPressed: () => widget.onSelect(title),
        child: Text(title.label, style: const TextStyle(fontSize: 14)),
      ),
    );
  }

  void _toggle() => _menu.isOpen ? _menu.close() : _menu.open();
}

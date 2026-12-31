import 'package:flutter/widgets.dart';

class FocusHome extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<FocusHome> createState() => _FocusHomeState();
}

class _FocusHomeState extends State<FocusHome> {
  FocusNode? _last;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _onFocusChange() {
    final focused = FocusManager.instance.primaryFocus;
    final isInside =
        focused != null && focused.nearestScope == FocusScope.of(context);
    if (!isInside) return;
    final last = _last;
    _last = focused;
    if (last == null || focused is FocusScopeNode || _canBeFocused(last)) {
      return;
    }
    focused.unfocus();
  }

  bool _canBeFocused(FocusNode node) =>
      node.enclosingScope != null && node.canRequestFocus;
}

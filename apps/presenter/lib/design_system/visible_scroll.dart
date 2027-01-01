import 'package:material_ui/material_ui.dart';

class VisibleScroll extends StatefulWidget {
  const new({required this.padding, required this.child, super.key});

  final EdgeInsets padding;
  final Widget child;

  @override
  State<VisibleScroll> createState() => _VisibleScrollState();
}

class _VisibleScrollState extends State<VisibleScroll> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
    child: Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _controller,
        primary: false,
        padding: widget.padding,
        child: widget.child,
      ),
    ),
  );
}

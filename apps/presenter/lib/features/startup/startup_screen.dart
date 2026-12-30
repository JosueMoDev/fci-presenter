import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presenter/design_system/app_name.dart';
import 'package:presenter/design_system/spacing.dart';
import 'package:presenter/features/startup/startup_notifier.dart';
import 'package:presenter/features/startup/widgets/loading_flame.dart';

class StartupScreen extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends ConsumerState<StartupScreen> {
  static const _fillTime = Duration(milliseconds: 400);

  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(startupProvider.select((state) => state.isOverdue), (_, _) {
      if (!_isOpen) _openLate();
    });
    if (_isOpen) return widget.child;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Spacing.medium,
          children: [
            TweenAnimationBuilder(
              tween: Tween<double>(
                begin: 0,
                end: ref.watch(startupProvider).progress,
              ),
              duration: _fillTime,
              onEnd: _openWhenFull,
              builder: (_, progress, _) => LoadingFlame(progress: progress),
            ),
            const Text(
              appName,
              style: TextStyle(fontSize: 16, letterSpacing: 3),
            ),
          ],
        ),
      ),
    );
  }

  void _openWhenFull() {
    if (ref.read(startupProvider).isFinished) setState(() => _isOpen = true);
  }

  void _openLate() {
    setState(() => _isOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La Biblia sigue cargando.')),
      );
    });
  }
}

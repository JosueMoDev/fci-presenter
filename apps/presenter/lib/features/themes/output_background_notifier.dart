import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:presenter/design_system/output_backgrounds.dart';

final NotifierProvider<OutputBackgroundNotifier, OutputBackgroundStyle>
outputBackgroundProvider = NotifierProvider(OutputBackgroundNotifier.new);

class OutputBackgroundNotifier extends Notifier<OutputBackgroundStyle> {
  @override
  OutputBackgroundStyle build() => OutputBackgroundStyle.purple;

  void select(OutputBackgroundStyle style) {
    if (style == state) return;
    state = style;
  }
}

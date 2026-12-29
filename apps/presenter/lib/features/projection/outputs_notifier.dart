import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<DisplayGateway> displayGatewayProvider = Provider(
  (ref) => throw UnimplementedError('Provided in bootstrap'),
);

final NotifierProvider<OutputsNotifier, OutputsState> outputsProvider =
    NotifierProvider(OutputsNotifier.new);

@immutable
class OutputsState {
  const new({
    this.connected = const [],
    this.openIds = const {},
    this.isBusy = false,
    this.hasFailed = false,
  });

  final List<Output> connected;
  final Set<String> openIds;
  final bool isBusy;
  final bool hasFailed;

  OutputsState copyWith({
    List<Output>? connected,
    Set<String>? openIds,
    bool? isBusy,
    bool? hasFailed,
  }) => OutputsState(
    connected: connected ?? this.connected,
    openIds: openIds ?? this.openIds,
    isBusy: isBusy ?? this.isBusy,
    hasFailed: hasFailed ?? this.hasFailed,
  );
}

class OutputsNotifier extends Notifier<OutputsState> {
  @override
  OutputsState build() {
    final subscription = ref
        .watch(displayGatewayProvider)
        .outputs
        .listen((connected) => state = state.copyWith(connected: connected));
    ref.onDispose(subscription.cancel);
    return const OutputsState();
  }

  Future<void> toggle(Output output) async {
    if (state.isBusy) return;
    state = state.copyWith(isBusy: true, hasFailed: false);

    final gateway = ref.read(displayGatewayProvider);
    final isOpen = state.openIds.contains(output.id);
    final hasSucceeded = isOpen
        ? await gateway.close(output.id)
        : await gateway.open(output.id);
    if (!ref.mounted) return;

    final openIds = {...state.openIds};
    if (isOpen) {
      openIds.remove(output.id);
    } else if (hasSucceeded) {
      openIds.add(output.id);
    }
    state = state.copyWith(
      openIds: openIds,
      isBusy: false,
      hasFailed: !hasSucceeded,
    );
  }
}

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
    this.busyIds = const {},
    this.hasFailed = false,
  });

  final List<Output> connected;
  final Set<String> openIds;
  final Set<String> busyIds;
  final bool hasFailed;

  OutputsState copyWith({
    List<Output>? connected,
    Set<String>? openIds,
    Set<String>? busyIds,
    bool? hasFailed,
  }) => OutputsState(
    connected: connected ?? this.connected,
    openIds: openIds ?? this.openIds,
    busyIds: busyIds ?? this.busyIds,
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
    final id = output.id;
    if (state.busyIds.contains(id)) return;
    state = state.copyWith(busyIds: {...state.busyIds, id}, hasFailed: false);

    final isOpen = state.openIds.contains(id);
    final hasSucceeded = await _change(id, isOpen: isOpen);
    if (!ref.mounted) return;

    final isOpenNow = !isOpen && hasSucceeded;
    state = state.copyWith(
      openIds: isOpenNow
          ? {...state.openIds, id}
          : state.openIds.difference({id}),
      busyIds: state.busyIds.difference({id}),
      hasFailed: state.hasFailed || !hasSucceeded,
    );
  }

  Future<bool> _change(String outputId, {required bool isOpen}) async {
    final gateway = ref.read(displayGatewayProvider);
    try {
      return isOpen
          ? await gateway.close(outputId)
          : await gateway.open(outputId);
    } on Object {
      return false;
    }
  }
}

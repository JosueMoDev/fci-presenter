typedef ShellMessage = ({String name, Object? argument});

abstract interface class Shell {
  Stream<ShellMessage> get messages;

  Future<Object?> request(String name, [Object? argument]);

  void send(String name, [Object? argument]);
}

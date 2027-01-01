import 'dart:isolate';

Future<T> runInBackground<T>(T Function() task) => Isolate.run(task);

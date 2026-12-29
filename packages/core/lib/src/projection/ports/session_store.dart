import 'package:core/src/projection/domain/session.dart';

abstract interface class SessionStore {
  Future<Session?> load();

  Future<void> save(Session session);
}

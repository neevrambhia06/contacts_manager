/// Sends queued changes to the server.
abstract interface class SyncEngine {
  /// Sends every change that is due. Does nothing when offline.
  Future<void> flush();

  /// Puts every failed change back in the queue and tries again.
  Future<void> retryFailed();
}

/// Whether a contact's latest local change has reached the server.
enum SyncStatus {
  synced,

  /// Waiting in the sync queue, including between automatic retries.
  pending,

  /// Automatic retries ran out, so the user has to retry.
  failed,
}

/// The kind of change waiting in the sync queue.
enum SyncOperation { create, update, delete }

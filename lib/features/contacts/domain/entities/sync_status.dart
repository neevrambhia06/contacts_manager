/// Whether a contact's latest local change has reached the server.
enum SyncStatus {
  synced,

  /// Waiting in the sync queue, including between automatic retries.
  pending,

  /// Automatic retries ran out or the server rejected the change, so the user
  /// has to retry or edit the contact.
  failed,
}

/// The kind of change waiting in the sync queue.
enum SyncOperation { create, update, delete }

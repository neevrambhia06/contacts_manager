import 'package:flutter/material.dart';

import '../../domain/entities/sync_status.dart';

/// Shows whether a contact's changes have reached the server.
class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({super.key, required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color, label) = switch (status) {
      SyncStatus.synced => (
        Icons.cloud_done_outlined,
        colors.outline,
        'Synced',
      ),
      SyncStatus.pending => (
        Icons.cloud_upload_outlined,
        colors.outline,
        'Waiting to sync',
      ),
      SyncStatus.failed => (Icons.error_outline, colors.error, 'Sync failed'),
    };
    return Tooltip(
      message: label,
      child: Icon(icon, size: 20, color: color),
    );
  }
}

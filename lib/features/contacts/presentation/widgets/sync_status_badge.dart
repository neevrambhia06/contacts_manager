import 'package:flutter/material.dart';

import '../../domain/entities/sync_status.dart';

/// Marks a contact whose changes have not reached the server.
class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({super.key, required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color, label) = switch (status) {
      SyncStatus.synced => (null, null, null),
      SyncStatus.pending => (
        Icons.cloud_upload_outlined,
        colors.outline,
        'Waiting to sync',
      ),
      SyncStatus.failed => (Icons.error_outline, colors.error, 'Sync failed'),
    };
    if (icon == null) return const SizedBox.shrink();
    return Tooltip(
      message: label,
      child: Icon(icon, size: 20, color: color),
    );
  }
}

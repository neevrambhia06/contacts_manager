import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/connectivity_service.dart';
import '../../contacts_di.dart';
import '../providers/sync_status_providers.dart';

/// Tells the user about changes that failed, or that wait for a connection.
class SyncBanner extends ConsumerWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final failed = ref.watch(failedCountProvider).value ?? 0;
    final pending = ref.watch(pendingChangesProvider).value;
    final isOnline = ref.watch(isOnlineProvider).value ?? true;

    if (failed > 0) {
      return _Banner(
        icon: Icons.sync_problem,
        text: '${_changes(failed)} failed to sync',
        background: colors.errorContainer,
        foreground: colors.onErrorContainer,
        action: TextButton(
          onPressed: () => ref.read(retryFailedProvider)(),
          child: const Text('Retry'),
        ),
      );
    }

    // The device can be on Wi-Fi without reaching the server, so a failed
    // connection counts as well.
    final isWaiting =
        pending != null &&
        pending.count > 0 &&
        (!isOnline || pending.isConnectionDown);
    if (isWaiting) {
      return _Banner(
        icon: Icons.cloud_off,
        text: '${_changes(pending.count)} waiting for connection',
        background: colors.surfaceContainerHigh,
        foreground: colors.onSurfaceVariant,
      );
    }
    return const SizedBox.shrink();
  }

  static String _changes(int count) =>
      count == 1 ? '1 change' : '$count changes';
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
    this.action,
  });

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: TextStyle(color: foreground)),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

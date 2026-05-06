// lib/features/settings/screens/settings_screen.dart
//
// Settings & Sync Screen — shows connectivity status, sync queue
// state, manual sync controls, and app info.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../modules/offline_sync/providers/sync_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Settings & Sync',
            style: TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w700, fontSize: 18,
                color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          // ── Connectivity card ──────────────────────────────
          _ConnectivityCard(isOnline: sync.isOnline)
              .animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),
          const SizedBox(height: 16),

          // ── Sync status card ───────────────────────────────
          _SyncStatusCard(sync: sync, ref: ref)
              .animate().fadeIn(delay: 80.ms, duration: 300.ms),
          const SizedBox(height: 16),

          // ── Queue breakdown ────────────────────────────────
          _QueueCard(sync: sync)
              .animate().fadeIn(delay: 140.ms, duration: 300.ms),
          const SizedBox(height: 16),

          // ── Actions ────────────────────────────────────────
          _ActionsCard(sync: sync, ref: ref)
              .animate().fadeIn(delay: 200.ms, duration: 300.ms),
          const SizedBox(height: 16),

          // ── App info ───────────────────────────────────────
          _AppInfoCard()
              .animate().fadeIn(delay: 260.ms, duration: 300.ms),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Connectivity card
// ─────────────────────────────────────────────────────────────
class _ConnectivityCard extends StatelessWidget {
  final bool isOnline;
  const _ConnectivityCard({required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? AppColors.success : AppColors.error;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
            color: color, size: 26,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isOnline ? 'Online' : 'Offline',
                style: TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700, fontSize: 17, color: color)),
            const SizedBox(height: 3),
            Text(
              isOnline
                  ? 'Connected — data will sync automatically.'
                  : 'No internet. Data stored locally until restored.',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ]),
        ),
        // Pulsing dot
        if (isOnline)
          Container(width: 10, height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle))
              .animate(onPlay: (c) => c.repeat())
              .scale(begin: const Offset(1,1), end: const Offset(1.6,1.6),
                  duration: 900.ms)
              .then()
              .scale(begin: const Offset(1.6,1.6), end: const Offset(1,1),
                  duration: 900.ms),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Sync status card
// ─────────────────────────────────────────────────────────────
class _SyncStatusCard extends StatelessWidget {
  final SyncState sync;
  final WidgetRef ref;
  const _SyncStatusCard({required this.sync, required this.ref});

  @override
  Widget build(BuildContext context) {
    final lastSync = sync.lastSyncAt;
    final timeStr  = lastSync == null
        ? 'Never synced'
        : DateFormat('dd MMM yyyy, hh:mm a').format(lastSync);

    return _SettingsCard(
      title: 'Sync Status',
      icon: Icons.sync_rounded,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Last sync time
        _InfoRow(
          icon: Icons.access_time_rounded,
          label: 'Last sync',
          value: timeStr,
        ),
        const SizedBox(height: 10),

        // Last sync message
        if (sync.lastSyncMessage != null)
          _InfoRow(
            icon: sync.hasError
                ? Icons.warning_amber_rounded
                : Icons.check_circle_rounded,
            label: 'Result',
            value: sync.lastSyncMessage!,
            valueColor: sync.hasError ? AppColors.warning : AppColors.success,
          ),

        const SizedBox(height: 14),

        // Sync now button
        SizedBox(
          width: double.infinity, height: 48,
          child: ElevatedButton.icon(
            onPressed: sync.isSyncing || !sync.isOnline
                ? null
                : () => ref.read(syncProvider.notifier).syncNow(),
            icon: sync.isSyncing
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.cloud_upload_rounded,
                    color: Colors.white, size: 20),
            label: Text(
              sync.isSyncing
                  ? 'Syncing…'
                  : sync.isOnline
                      ? 'Sync Now'
                      : 'Offline — Cannot Sync',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.surfaceVariant,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13)),
              elevation: 0,
            ),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Queue card
// ─────────────────────────────────────────────────────────────
class _QueueCard extends StatelessWidget {
  final SyncState sync;
  const _QueueCard({required this.sync});

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'Sync Queue',
      icon: Icons.queue_rounded,
      child: Column(children: [
        _QueueRow(
          label: 'Pending',
          count: sync.pendingCount,
          color: sync.pendingCount > 0 ? AppColors.warning : AppColors.success,
          icon: Icons.hourglass_top_rounded,
        ),
        const Divider(height: 20, color: AppColors.glassBorder),
        _QueueRow(
          label: 'Failed (max 5 retries)',
          count: sync.failedCount,
          color: sync.failedCount > 0 ? AppColors.error : AppColors.success,
          icon: Icons.error_outline_rounded,
        ),
      ]),
    );
  }
}

class _QueueRow extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  const _QueueRow({required this.label, required this.count,
      required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: color, size: 18),
    const SizedBox(width: 10),
    Expanded(child: Text(label,
        style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 13, color: AppColors.textPrimary))),
    AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text('$count',
          key: ValueKey(count),
          style: TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w700, fontSize: 18, color: color)),
    ),
  ]);
}

// ─────────────────────────────────────────────────────────────
// Actions card
// ─────────────────────────────────────────────────────────────
class _ActionsCard extends StatelessWidget {
  final SyncState sync;
  final WidgetRef ref;
  const _ActionsCard({required this.sync, required this.ref});

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      title: 'Queue Actions',
      icon: Icons.settings_rounded,
      child: Column(children: [
        // Retry failed
        _ActionTile(
          icon: Icons.replay_rounded,
          label: 'Retry Failed Items',
          subtitle: sync.failedCount > 0
              ? '${sync.failedCount} item(s) will be re-queued'
              : 'No failed items',
          enabled: sync.failedCount > 0 && sync.isOnline,
          color: AppColors.warning,
          onTap: () async {
            await ref.read(syncProvider.notifier).retryFailed();
            if (context.mounted) {
              _showSnack(context, '🔄 Retrying ${sync.failedCount} failed items');
            }
          },
        ),
        const Divider(height: 1, color: AppColors.glassBorder),

        // Clear all
        _ActionTile(
          icon: Icons.delete_sweep_rounded,
          label: 'Clear Entire Queue',
          subtitle: 'Permanently removes all queued operations',
          enabled: sync.pendingCount > 0 || sync.failedCount > 0,
          color: AppColors.error,
          onTap: () async {
            final confirm = await _confirmDialog(context);
            if (confirm == true) {
              await ref.read(syncProvider.notifier).clearAll();
              if (context.mounted) {
                _showSnack(context, '🗑 Sync queue cleared');
              }
            }
          },
        ),
      ]),
    );
  }

  void _showSnack(BuildContext ctx, String msg) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
      backgroundColor: AppColors.surfaceVariant,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<bool?> _confirmDialog(BuildContext ctx) => showDialog<bool>(
    context: ctx,
    builder: (_) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Clear Queue?',
          style: TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      content: const Text(
          'This will permanently remove all pending and failed sync operations. '
          'Unsynced data may be lost.',
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 13, color: AppColors.textSecondary)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel',
              style: TextStyle(color: AppColors.textSecondary,
                  fontFamily: 'Poppins')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Clear',
              style: TextStyle(color: AppColors.error,
                  fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label,
      required this.subtitle, required this.enabled,
      required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon,
        color: enabled ? color : AppColors.textHint, size: 22),
    title: Text(label,
        style: TextStyle(fontFamily: 'Poppins', fontSize: 13,
            fontWeight: FontWeight.w600,
            color: enabled ? AppColors.textPrimary : AppColors.textHint)),
    subtitle: Text(subtitle,
        style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 11, color: AppColors.textSecondary)),
    trailing: Icon(Icons.chevron_right_rounded,
        color: enabled ? AppColors.textSecondary : AppColors.textHint),
    onTap: enabled ? onTap : null,
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
  );
}

// ─────────────────────────────────────────────────────────────
// App info card
// ─────────────────────────────────────────────────────────────
class _AppInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _SettingsCard(
    title: 'About',
    icon: Icons.info_outline_rounded,
    child: Column(children: const [
      _InfoRow(icon: Icons.apps_rounded,
          label: 'App', value: 'Smart Event Check-in'),
      SizedBox(height: 8),
      _InfoRow(icon: Icons.code_rounded,
          label: 'Version', value: '1.0.0'),
      SizedBox(height: 8),
      _InfoRow(icon: Icons.storage_rounded,
          label: 'Database', value: 'Hive (offline-first)'),
      SizedBox(height: 8),
      _InfoRow(icon: Icons.cloud_rounded,
          label: 'Sync', value: 'Firebase (optional)'),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────
// Shared sub-widgets
// ─────────────────────────────────────────────────────────────
class _SettingsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _SettingsCard({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.glassBorder, width: 0.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w600, fontSize: 14,
                color: AppColors.textPrimary)),
      ]),
      const SizedBox(height: 16),
      child,
    ]),
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color? valueColor;
  const _InfoRow({required this.icon, required this.label,
      required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 14, color: AppColors.textSecondary),
    const SizedBox(width: 8),
    Text('$label:',
        style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 12, color: AppColors.textSecondary)),
    const SizedBox(width: 6),
    Expanded(
      child: Text(value,
          style: TextStyle(fontFamily: 'Poppins',
              fontSize: 12, fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary),
          overflow: TextOverflow.ellipsis),
    ),
  ]);
}

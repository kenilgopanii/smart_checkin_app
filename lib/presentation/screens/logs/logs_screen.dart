// lib/presentation/screens/logs/logs_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/checkin_log_entity.dart';
import '../../providers/app_providers.dart';

class LogsScreen extends ConsumerStatefulWidget {
  final String eventId;
  const LogsScreen({super.key, required this.eventId});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(checkinLogsStreamProvider(widget.eventId));
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Logs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontFamily: 'Poppins'),
              decoration: InputDecoration(
                hintText: 'Search by name or student ID…',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textSecondary, size: 20),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            color: AppColors.textHint, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Stats bar
          logsAsync.when(
            data: (logs) => _LogsStats(logs: logs),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),

          // Log list
          Expanded(
            child: logsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (logs) {
                final filtered = query.isEmpty
                    ? logs
                    : logs
                        .where((l) =>
                            l.participantName
                                .toLowerCase()
                                .contains(query.toLowerCase()) ||
                            l.studentId
                                .toLowerCase()
                                .contains(query.toLowerCase()))
                        .toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off_rounded,
                            size: 50, color: AppColors.textHint),
                        const SizedBox(height: 12),
                        Text(
                          query.isEmpty
                              ? 'No check-ins yet'
                              : 'No results for "$query"',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ).animate().fadeIn(),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: AppColors.glassBorder),
                  itemBuilder: (context, i) {
                    return _LogTile(log: filtered[i])
                        .animate(delay: (i * 30).ms)
                        .fadeIn(duration: 300.ms);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Filter Logs',
                style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 20),
            _FilterChips(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _LogsStats extends StatelessWidget {
  final List<CheckinLogEntity> logs;
  const _LogsStats({required this.logs});

  @override
  Widget build(BuildContext context) {
    final total = logs.length;
    final unique = logs.where((l) => !l.isDuplicate).length;
    final dups = logs.where((l) => l.isDuplicate).length;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MiniStat(label: 'Total', value: '$total', color: AppColors.textPrimary),
          _MiniStat(label: 'Unique', value: '$unique', color: AppColors.success),
          _MiniStat(label: 'Duplicates', value: '$dups', color: AppColors.warning),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: color)),
        Text(label,
            style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 10, color: AppColors.textHint)),
      ],
    );
  }
}

class _FilterChips extends StatefulWidget {
  @override
  State<_FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends State<_FilterChips> {
  String _selected = 'All';
  final _options = ['All', 'QR Only', 'Manual Only', 'Duplicates Only'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: _options.map((opt) {
        final selected = _selected == opt;
        return ChoiceChip(
          label: Text(opt,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: selected ? Colors.white : AppColors.textSecondary)),
          selected: selected,
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surfaceVariant,
          onSelected: (_) => setState(() => _selected = opt),
        );
      }).toList(),
    );
  }
}

class _LogTile extends StatelessWidget {
  final CheckinLogEntity log;
  const _LogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final isSuccess = !log.isDuplicate;
    final color = isSuccess ? AppColors.success : AppColors.warning;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Method icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              log.isDuplicate
                  ? Icons.warning_rounded
                  : (log.method == 'qr'
                      ? Icons.qr_code_rounded
                      : Icons.keyboard_rounded),
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.participantName,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  log.studentId,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textHint),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('HH:mm:ss').format(log.timestamp),
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  if (log.isDuplicate)
                    _Badge('DUPLICATE', AppColors.warning)
                  else
                    _Badge(log.method.toUpperCase(), AppColors.primary),
                  if (!log.isSynced) ...[
                    const SizedBox(width: 4),
                    _Badge('OFFLINE', AppColors.textHint),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: color)),
    );
  }
}

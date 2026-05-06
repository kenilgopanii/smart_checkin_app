// lib/features/logs/screens/logs_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/logs_provider.dart';
import '../../../core/theme/app_theme.dart';

class LogsScreen extends ConsumerStatefulWidget {
  final String? eventId; // null = show all
  final String  eventName;

  const LogsScreen({
    super.key,
    this.eventId,
    this.eventName = 'All Events',
  });

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  // resolve which provider to use
  LogsNotifier get _notifier => widget.eventId != null
      ? ref.read(logsProvider(widget.eventId!).notifier)
      : ref.read(allLogsProvider.notifier);

  LogsState _watchState() => widget.eventId != null
      ? ref.watch(logsProvider(widget.eventId!))
      : ref.watch(allLogsProvider);

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _watchState();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(state),
      body: Column(children: [
        // ── Search bar ──────────────────────────────────────
        _SearchBar(
          controller: _searchCtrl,
          onChanged: _notifier.setQuery,
          onClear: () {
            _searchCtrl.clear();
            _notifier.clearSearch();
          },
        ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1),

        // ── Stats strip ─────────────────────────────────────
        if (!state.isLoading)
          _StatsStrip(state: state)
              .animate().fadeIn(delay: 100.ms, duration: 300.ms),

        // ── Filter chips ─────────────────────────────────────
        _FilterRow(
          current: state.filter,
          onSelect: _notifier.setFilter,
        ).animate().fadeIn(delay: 150.ms, duration: 300.ms),

        const Divider(height: 1, color: AppColors.glassBorder),

        // ── List ─────────────────────────────────────────────
        Expanded(
          child: state.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary))
              : state.filtered.isEmpty
                  ? _EmptyState(
                      query: state.query,
                      filter: state.filter,
                      onClear: () {
                        _searchCtrl.clear();
                        _notifier.clearSearch();
                        _notifier.setFilter(LogFilter.all);
                      },
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      onRefresh: () async => _notifier.refresh(),
                      child: ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: state.filtered.length,
                        itemBuilder: (ctx, i) {
                          final entry = state.filtered[i];
                          return _LogTile(
                            entry: entry,
                            query: state.query,
                            showEvent: widget.eventId == null,
                          )
                              .animate()
                              .fadeIn(
                                delay: (i * 30).clamp(0, 300).ms,
                                duration: 250.ms,
                              )
                              .slideX(begin: 0.05);
                        },
                      ),
                    ),
        ),
      ]),
    );
  }

  AppBar _buildAppBar(LogsState state) => AppBar(
    backgroundColor: AppColors.background,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded,
          color: AppColors.textPrimary, size: 20),
      onPressed: () => Navigator.of(context).pop(),
    ),
    title: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
      const Text('Attendance Logs',
          style: TextStyle(fontFamily: 'Poppins',
              fontWeight: FontWeight.w700, fontSize: 17,
              color: AppColors.textPrimary)),
      Text(widget.eventName,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 11, color: AppColors.textSecondary)),
    ]),
    actions: [
      IconButton(
        icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
        onPressed: _notifier.refresh,
        tooltip: 'Refresh',
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────
// Search bar
// ─────────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(
            fontFamily: 'Poppins', fontSize: 14,
            color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search by name or student ID…',
          hintStyle: const TextStyle(
              fontFamily: 'Poppins', fontSize: 13,
              color: AppColors.textHint),
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.primary, size: 22),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: AppColors.textHint, size: 20),
                  onPressed: onClear,
                )
              : null,
          filled: true,
          fillColor: AppColors.surfaceVariant,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.glassBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.glassBorder, width: 0.8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Stats strip
// ─────────────────────────────────────────────────────────────
class _StatsStrip extends StatelessWidget {
  final LogsState state;
  const _StatsStrip({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(children: [
        _Chip(label: '${state.totalCount} total',
            color: AppColors.primary),
        const SizedBox(width: 8),
        _Chip(label: '${state.successCount} success',
            color: AppColors.success),
        const SizedBox(width: 8),
        if (state.duplicateCount > 0)
          _Chip(label: '${state.duplicateCount} dup',
              color: AppColors.warning),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Text(label,
        style: TextStyle(fontFamily: 'Poppins',
            fontSize: 11, fontWeight: FontWeight.w600, color: color)),
  );
}

// ─────────────────────────────────────────────────────────────
// Filter chips row
// ─────────────────────────────────────────────────────────────
class _FilterRow extends StatelessWidget {
  final LogFilter current;
  final ValueChanged<LogFilter> onSelect;
  const _FilterRow({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: LogFilter.values.map((f) {
          final isSelected = f == current;
          return GestureDetector(
            onTap: () => onSelect(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.glassBorder,
                ),
              ),
              child: Text(f.label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected
                        ? Colors.white : AppColors.textSecondary,
                  )),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Log tile
// ─────────────────────────────────────────────────────────────
class _LogTile extends StatelessWidget {
  final LogEntry entry;
  final String   query;
  final bool     showEvent;

  const _LogTile({
    required this.entry,
    required this.query,
    required this.showEvent,
  });

  @override
  Widget build(BuildContext context) {
    final isQr       = entry.method == 'qr';
    final statusColor = entry.isDuplicate
        ? AppColors.warning
        : entry.isSuccess
            ? AppColors.success
            : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.2),
          width: 0.8,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          // Method icon circle
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isQr ? Icons.qr_code_rounded : Icons.keyboard_rounded,
              color: statusColor, size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Main info
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Name with highlight
              _HighlightText(
                text: entry.participantName,
                query: query,
                baseStyle: const TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600, fontSize: 14,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 3),
              // ID row
              Row(children: [
                const Icon(Icons.badge_rounded,
                    size: 12, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                _HighlightText(
                  text: entry.studentId,
                  query: query,
                  baseStyle: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ]),
              // Event name (global view only)
              if (showEvent) ...[
                const SizedBox(height: 3),
                Row(children: [
                  const Icon(Icons.event_rounded,
                      size: 12, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(entry.eventName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'Poppins',
                            fontSize: 11, color: AppColors.textHint)),
                  ),
                ]),
              ],
            ]),
          ),

          // Right side: time + badges
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(DateFormat('hh:mm a').format(entry.timestamp),
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            Text(DateFormat('dd MMM').format(entry.timestamp),
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 10, color: AppColors.textHint)),
            const SizedBox(height: 6),
            Row(mainAxisSize: MainAxisSize.min, children: [
              // Sync dot
              if (!entry.isSynced)
                Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('OFFLINE',
                      style: TextStyle(fontFamily: 'Poppins',
                          fontSize: 8, color: AppColors.info,
                          fontWeight: FontWeight.w700)),
                ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  entry.isDuplicate ? 'DUP' : entry.isSuccess ? 'OK' : 'ERR',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 9, fontWeight: FontWeight.w700,
                      color: statusColor),
                ),
              ),
            ]),
          ]),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Highlighted search text
// ─────────────────────────────────────────────────────────────
class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle baseStyle;

  const _HighlightText({
    required this.text,
    required this.query,
    required this.baseStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text, style: baseStyle);

    final lower = text.toLowerCase();
    final q     = query.toLowerCase();
    final idx   = lower.indexOf(q);

    if (idx < 0) return Text(text, style: baseStyle);

    return RichText(
      text: TextSpan(children: [
        if (idx > 0)
          TextSpan(text: text.substring(0, idx), style: baseStyle),
        TextSpan(
          text: text.substring(idx, idx + q.length),
          style: baseStyle.copyWith(
            color: AppColors.accent,
            backgroundColor: AppColors.accent.withValues(alpha: 0.15),
            fontWeight: FontWeight.w700,
          ),
        ),
        if (idx + q.length < text.length)
          TextSpan(
              text: text.substring(idx + q.length), style: baseStyle),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String    query;
  final LogFilter filter;
  final VoidCallback onClear;

  const _EmptyState({
    required this.query,
    required this.filter,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isFiltered = query.isNotEmpty || filter != LogFilter.all;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Icon(
                isFiltered
                    ? Icons.search_off_rounded
                    : Icons.assignment_rounded,
                size: 40,
                color: AppColors.textHint,
              ),
            ).animate()
              .scale(duration: 500.ms, curve: Curves.elasticOut),

            const SizedBox(height: 24),

            Text(
              isFiltered ? 'No matches found' : 'No logs yet',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700, fontSize: 18,
                  color: AppColors.textPrimary),
            ),

            const SizedBox(height: 8),

            Text(
              isFiltered
                  ? 'Try a different search term or filter.'
                  : 'Check-in logs will appear here once participants start checking in.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            ),

            if (isFiltered) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.clear_all_rounded, size: 18),
                label: const Text('Clear filters',
                    style: TextStyle(fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

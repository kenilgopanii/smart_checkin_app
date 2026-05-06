import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:ui';
import '../providers/logs_provider.dart';
import '../../../core/theme/app_theme.dart';

class LogsScreen extends ConsumerStatefulWidget {
  final String? eventId;
  final String eventName;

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

  LogsNotifier get _notifier => widget.eventId != null
      ? ref.read(logsProvider(widget.eventId!).notifier)
      : ref.read(allLogsProvider.notifier);

  LogsState _watchState() => widget.eventId != null
      ? ref.watch(logsProvider(widget.eventId!))
      : ref.watch(allLogsProvider);

  @override
  Widget build(BuildContext context) {
    final state = _watchState();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E293B),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildSearchAndFilters(state),
                
                Expanded(
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                      : _buildLogsList(state),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.eventName,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Audit Logs & Attendance History',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.playlist_add_check_rounded, color: AppColors.primary),
            tooltip: 'Seed Demo Data',
            onPressed: () async {
              await _notifier.seedDemoData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Demo logs seeded successfully!')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppColors.primary),
            onPressed: () {
              // PDF Export Placeholder
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Generating PDF report...')),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildSearchAndFilters(LogsState state) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _notifier.setQuery,
              style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
              decoration: InputDecoration(
                hintText: 'Search participants...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                suffixIcon: _searchCtrl.text.isNotEmpty 
                  ? IconButton(icon: const Icon(Icons.clear, color: Colors.white30), onPressed: () {
                      _searchCtrl.clear();
                      _notifier.clearSearch();
                    })
                  : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ).animate().fade(delay: 100.ms, duration: 400.ms),
        
        const SizedBox(height: 16),
        
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _FilterChip(
                label: 'All Logs',
                isSelected: state.filter == LogFilter.all,
                onTap: () => _notifier.setFilter(LogFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Success',
                isSelected: state.filter == LogFilter.successful,
                onTap: () => _notifier.setFilter(LogFilter.successful),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Duplicates',
                isSelected: state.filter == LogFilter.duplicates,
                onTap: () => _notifier.setFilter(LogFilter.duplicates),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Offline',
                isSelected: state.filter == LogFilter.qrOnly,
                onTap: () => _notifier.setFilter(LogFilter.qrOnly),
              ),
            ],
          ),
        ).animate().fade(delay: 200.ms, duration: 400.ms),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildLogsList(LogsState state) {
    if (state.filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_toggle_off_rounded, size: 64, color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 16),
            Text(
              'No logs found',
              style: TextStyle(color: Colors.white.withOpacity(0.3), fontFamily: 'Poppins'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: state.filtered.length,
      itemBuilder: (context, index) {
        final entry = state.filtered[index];
        return _LogCard(entry: entry)
            .animate()
            .fade(duration: 300.ms, delay: (index * 50).ms)
            .slideX(begin: 0.1);
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.primary : Colors.white.withOpacity(0.1)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
            fontFamily: 'Poppins',
          ),
        ),
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final dynamic entry; // CheckinLogModel

  const _LogCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final bool isDuplicate = entry['isDuplicate'] ?? false;
    final DateTime time = entry['timestamp'] is DateTime 
        ? entry['timestamp'] 
        : DateTime.parse(entry['timestamp']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDuplicate ? AppColors.error.withOpacity(0.1) : AppColors.success.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDuplicate ? Icons.copy_rounded : Icons.check_circle_rounded,
              color: isDuplicate ? AppColors.error : AppColors.success,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry['participantName'] ?? 'Unknown Participant',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  'ID: ${entry['studentId'] ?? 'N/A'} • Method: ${entry['method']?.toUpperCase() ?? 'QR'}',
                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('HH:mm').format(time),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Text(
                DateFormat('MMM dd').format(time),
                style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

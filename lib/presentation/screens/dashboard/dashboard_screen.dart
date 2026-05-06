// lib/presentation/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../domain/entities/event_entity.dart';
import '../../../domain/entities/checkin_log_entity.dart';
import '../../providers/app_providers.dart';

class DashboardScreen extends ConsumerWidget {
  final String eventId;
  const DashboardScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(selectedEventProvider(eventId));
    final logsAsync = ref.watch(checkinLogsStreamProvider(eventId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Dashboard'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => context.push('${AppRoutes.checkin}?eventId=$eventId'),
          ),
        ],
      ),
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (event) {
          if (event == null) {
            return const Center(child: Text('Event not found'));
          }
          return logsAsync.when(
            data: (logs) => _DashboardBody(event: event, logs: logs),
            loading: () => _DashboardBody(event: event, logs: const []),
            error: (e, _) => Center(child: Text('Error: $e')),
          );
        },
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final EventEntity event;
  final List<CheckinLogEntity> logs;

  const _DashboardBody({required this.event, required this.logs});

  @override
  Widget build(BuildContext context) {
    final uniqueLogs = logs.where((l) => !l.isDuplicate).toList();
    final duplicateCount = logs.where((l) => l.isDuplicate).length;
    final qrCount = uniqueLogs.where((l) => l.method == 'qr').length;
    final manualCount = uniqueLogs.where((l) => l.method == 'manual').length;
    final occupancy = event.occupancyRate;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Capacity Gauge
        _CapacityCard(
          checkedIn: event.checkedInCount,
          capacity: event.maxCapacity,
          occupancy: occupancy,
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),

        const SizedBox(height: 12),

        // Stats row
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Checked In',
                value: '${event.checkedInCount}',
                icon: Icons.how_to_reg_rounded,
                color: AppColors.success,
              ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2, end: 0),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Remaining',
                value: '${event.remainingCapacity}',
                icon: Icons.event_seat_rounded,
                color: AppColors.info,
              ).animate(delay: 150.ms).fadeIn().slideY(begin: 0.2, end: 0),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Duplicates',
                value: '$duplicateCount',
                icon: Icons.warning_amber_rounded,
                color: AppColors.warning,
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2, end: 0),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Method breakdown
        _MethodCard(qrCount: qrCount, manualCount: manualCount)
            .animate(delay: 250.ms)
            .fadeIn()
            .slideY(begin: 0.2, end: 0),

        const SizedBox(height: 12),

        // Hourly chart
        if (logs.isNotEmpty)
          _HourlyChart(logs: uniqueLogs)
              .animate(delay: 300.ms)
              .fadeIn()
              .slideY(begin: 0.2, end: 0),

        if (logs.isNotEmpty) const SizedBox(height: 12),

        // Recent activity
        _RecentActivity(logs: logs.take(5).toList())
            .animate(delay: 350.ms)
            .fadeIn()
            .slideY(begin: 0.2, end: 0),
      ],
    );
  }
}

class _CapacityCard extends StatelessWidget {
  final int checkedIn;
  final int capacity;
  final double occupancy;
  const _CapacityCard(
      {required this.checkedIn,
      required this.capacity,
      required this.occupancy});

  Color get _barColor {
    if (occupancy >= 0.9) return AppColors.error;
    if (occupancy >= 0.75) return AppColors.warning;
    return AppColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.2),
            AppColors.accent.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Crowd Capacity',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppColors.textPrimary)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _barColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(occupancy * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      color: _barColor,
                      fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$checkedIn',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 40,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '/ $capacity',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: occupancy.clamp(0.0, 1.0),
              backgroundColor: AppColors.glassFill,
              color: _barColor,
              minHeight: 10,
            ),
          ),
          if (occupancy >= 0.9)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(Icons.warning_rounded, color: AppColors.error, size: 14),
                  const SizedBox(width: 6),
                  const Text('⚠️ Critical capacity — consider halting check-ins',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.error)),
                ],
              ),
            )
          else if (occupancy >= 0.75)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: AppColors.warning, size: 14),
                  const SizedBox(width: 6),
                  const Text('Approaching capacity limit',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.warning)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                  color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: AppColors.textHint)),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  final int qrCount;
  final int manualCount;
  const _MethodCard({required this.qrCount, required this.manualCount});

  @override
  Widget build(BuildContext context) {
    final total = qrCount + manualCount;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Check-in Method',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _MethodBar(
                      label: 'QR Code',
                      count: qrCount,
                      total: total,
                      color: AppColors.primary,
                      icon: Icons.qr_code_rounded)),
              const SizedBox(width: 14),
              Expanded(
                  child: _MethodBar(
                      label: 'Manual',
                      count: manualCount,
                      total: total,
                      color: AppColors.accent,
                      icon: Icons.keyboard_rounded)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MethodBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;
  final IconData icon;
  const _MethodBar(
      {required this.label,
      required this.count,
      required this.total,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? count / total : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct.clamp(0.0, 1.0),
            backgroundColor: color.withOpacity(0.1),
            color: color,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$count (${(pct * 100).toStringAsFixed(0)}%)',
          style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: color),
        ),
      ],
    );
  }
}

class _HourlyChart extends StatelessWidget {
  final List<CheckinLogEntity> logs;
  const _HourlyChart({required this.logs});

  @override
  Widget build(BuildContext context) {
    // Group by hour
    final Map<int, int> byHour = {};
    for (final log in logs) {
      final h = log.timestamp.hour;
      byHour[h] = (byHour[h] ?? 0) + 1;
    }
    if (byHour.isEmpty) return const SizedBox();

    final sortedHours = byHour.keys.toList()..sort();
    final spots = sortedHours.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), byHour[sortedHours[e.key]]!.toDouble());
    }).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Check-ins Over Time',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.glassBorder,
                    strokeWidth: 0.5,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (v, _) => Text(
                        '${v.toInt()}',
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9,
                            color: AppColors.textHint),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx < 0 || idx >= sortedHours.length) {
                          return const SizedBox();
                        }
                        final h = sortedHours[idx];
                        return Text(
                          '${h.toString().padLeft(2, '0')}h',
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 9,
                              color: AppColors.textHint),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    dotData: FlDotData(
                      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                        radius: 4,
                        color: AppColors.primary,
                        strokeColor: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.3),
                          AppColors.primary.withOpacity(0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  final List<CheckinLogEntity> logs;
  const _RecentActivity({required this.logs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recent Activity',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          if (logs.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No check-ins yet',
                    style: TextStyle(
                        fontFamily: 'Poppins', color: AppColors.textHint)),
              ),
            )
          else
            ...logs.map((log) => _ActivityTile(log: log)),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final CheckinLogEntity log;
  const _ActivityTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final color = log.isDuplicate ? AppColors.warning : AppColors.success;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(
              log.isDuplicate
                  ? Icons.warning_rounded
                  : (log.method == 'qr'
                      ? Icons.qr_code_rounded
                      : Icons.keyboard_rounded),
              size: 14,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.participantName,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                ),
                Text(
                  '${log.studentId} • ${log.method.toUpperCase()}',
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.textHint),
                ),
              ],
            ),
          ),
          Text(
            DateFormat('HH:mm').format(log.timestamp),
            style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

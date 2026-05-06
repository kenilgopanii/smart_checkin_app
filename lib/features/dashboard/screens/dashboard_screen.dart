// lib/features/dashboard/screens/dashboard_screen.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/dashboard_provider.dart';
import '../../../core/theme/app_theme.dart';

class DashboardScreen extends ConsumerWidget {
  final String eventId;
  const DashboardScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(dashboardProvider(eventId));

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
        title: const Text('Dashboard',
            style: TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w700, fontSize: 18,
                color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: () =>
                ref.read(dashboardProvider(eventId).notifier).refresh(),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppColors.error,
                  fontFamily: 'Poppins')),
        ),
        data: (stats) => RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () async =>
              ref.read(dashboardProvider(eventId).notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Event header
              _EventHeader(stats: stats)
                  .animate().fadeIn(duration: 350.ms).slideY(begin: -0.15),
              const SizedBox(height: 20),

              // Crowd status banner
              _CrowdBanner(stats: stats)
                  .animate().fadeIn(delay: 80.ms, duration: 350.ms),
              const SizedBox(height: 20),

              // 4 stat cards
              _StatsGrid(stats: stats)
                  .animate().fadeIn(delay: 140.ms, duration: 350.ms),
              const SizedBox(height: 20),

              // Occupancy ring
              _OccupancyCard(stats: stats)
                  .animate().fadeIn(delay: 200.ms, duration: 350.ms),
              const SizedBox(height: 20),

              // Method breakdown
              _MethodCard(stats: stats)
                  .animate().fadeIn(delay: 260.ms, duration: 350.ms),
              const SizedBox(height: 20),

              // Hourly bar chart
              _HourlyChart(buckets: stats.hourlyBuckets, peak: stats.peakHour)
                  .animate().fadeIn(delay: 320.ms, duration: 350.ms),
              const SizedBox(height: 20),

              // Recent activity
              _RecentActivity(logs: stats.recentLogs)
                  .animate().fadeIn(delay: 380.ms, duration: 350.ms),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Event Header
// ─────────────────────────────────────────────────────────────
class _EventHeader extends StatelessWidget {
  final DashboardStats stats;
  const _EventHeader({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2D1B69), Color(0xFF0D0E1A)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder, width: 0.8),
      ),
      child: Row(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.event_rounded, color: AppColors.primary, size: 26),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(stats.eventName,
                style: const TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700, fontSize: 17,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _statusColor(stats.status).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(stats.status.toUpperCase(),
                    style: TextStyle(fontFamily: 'Poppins', fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _statusColor(stats.status))),
              ),
              const SizedBox(width: 8),
              Text('Live Dashboard',
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 11, color: AppColors.textSecondary)),
            ]),
          ]),
        ),
        // Live dot
        Column(children: [
          Container(width: 10, height: 10,
              decoration: const BoxDecoration(
                  color: AppColors.success, shape: BoxShape.circle))
              .animate(onPlay: (c) => c.repeat())
              .scale(begin: const Offset(1, 1), end: const Offset(1.5, 1.5),
                  duration: 800.ms, curve: Curves.easeInOut)
              .then()
              .scale(begin: const Offset(1.5, 1.5), end: const Offset(1, 1),
                  duration: 800.ms),
          const SizedBox(height: 4),
          const Text('LIVE', style: TextStyle(fontFamily: 'Poppins',
              fontSize: 9, color: AppColors.success, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }

  Color _statusColor(String s) => switch (s) {
    'active'    => AppColors.success,
    'upcoming'  => AppColors.info,
    'completed' => AppColors.textSecondary,
    _           => AppColors.warning,
  };
}

// ─────────────────────────────────────────────────────────────
// Crowd Banner
// ─────────────────────────────────────────────────────────────
class _CrowdBanner extends StatelessWidget {
  final DashboardStats stats;
  const _CrowdBanner({required this.stats});

  Color get _bg => switch (stats.crowdLevel) {
    CrowdLevel.safe     => AppColors.success,
    CrowdLevel.moderate => AppColors.warning,
    CrowdLevel.full     => AppColors.error,
  };

  String get _desc => switch (stats.crowdLevel) {
    CrowdLevel.safe     => 'Crowd is well within safe limits.',
    CrowdLevel.moderate => 'Crowd is building up. Monitor closely.',
    CrowdLevel.full     => 'Maximum capacity reached! No new entry.',
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _bg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _bg.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(children: [
        Text(stats.crowdLevel.emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Crowd Level: ${stats.crowdLevel.label}',
                style: TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700, fontSize: 15, color: _bg)),
            const SizedBox(height: 3),
            Text(_desc,
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, color: AppColors.textSecondary)),
          ]),
        ),
        Text('${(stats.occupancy * 100).toStringAsFixed(0)}%',
            style: TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w800, fontSize: 22, color: _bg)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 4 Stat Cards
// ─────────────────────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final DashboardStats stats;
  const _StatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: [
        _StatCard(
          icon: Icons.groups_rounded,
          label: 'Total Registered',
          value: '${stats.totalParticipants}',
          color: AppColors.primary,
        ),
        _StatCard(
          icon: Icons.how_to_reg_rounded,
          label: 'Checked In',
          value: '${stats.checkedIn}',
          color: AppColors.success,
        ),
        _StatCard(
          icon: Icons.event_seat_rounded,
          label: 'Remaining',
          value: '${stats.remaining < 0 ? 0 : stats.remaining}',
          color: stats.isFull ? AppColors.error : AppColors.accent,
        ),
        _StatCard(
          icon: Icons.warning_amber_rounded,
          label: 'Duplicates',
          value: '${stats.duplicates}',
          color: AppColors.warning,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.icon, required this.label,
      required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 0.8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const Spacer(),
        Text(value,
            style: TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w800, fontSize: 26, color: color)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 11, color: AppColors.textSecondary)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Occupancy Ring
// ─────────────────────────────────────────────────────────────
class _OccupancyCard extends StatelessWidget {
  final DashboardStats stats;
  const _OccupancyCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final pct   = (stats.occupancy * 100).toStringAsFixed(1);
    final color = switch (stats.crowdLevel) {
      CrowdLevel.safe     => AppColors.success,
      CrowdLevel.moderate => AppColors.warning,
      CrowdLevel.full     => AppColors.error,
    };

    return _DashCard(
      title: 'Occupancy',
      icon: Icons.donut_large_rounded,
      child: Row(children: [
        // Donut chart
        SizedBox(
          width: 140, height: 140,
          child: PieChart(PieChartData(
            startDegreeOffset: -90,
            sectionsSpace: 0,
            centerSpaceRadius: 44,
            sections: [
              PieChartSectionData(
                value: stats.occupancy.clamp(0.0, 1.0),
                color: color,
                radius: 22,
                title: '',
              ),
              PieChartSectionData(
                value: 1 - stats.occupancy.clamp(0.0, 1.0),
                color: AppColors.glassBorder,
                radius: 22,
                title: '',
              ),
            ],
          )),
        ),
        const SizedBox(width: 8),
        // Center label overlay is not in fl_chart PieChart easily,
        // so we overlay with a Stack
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            _OccRow(label: 'Capacity',  value: '${stats.maxCapacity}', color: AppColors.textSecondary),
            const SizedBox(height: 8),
            _OccRow(label: 'Checked In', value: '${stats.checkedIn}', color: color),
            const SizedBox(height: 8),
            _OccRow(label: 'Remaining', value: '${stats.remaining < 0 ? 0 : stats.remaining}', color: AppColors.accent),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$pct% occupied',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, fontWeight: FontWeight.w700, color: color)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _OccRow extends StatelessWidget {
  final String label, value;
  final Color color;
  const _OccRow({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(fontFamily: 'Poppins',
          fontSize: 12, color: AppColors.textSecondary)),
      Text(value, style: TextStyle(fontFamily: 'Poppins',
          fontSize: 13, fontWeight: FontWeight.w700, color: color)),
    ],
  );
}

// ─────────────────────────────────────────────────────────────
// Method Breakdown
// ─────────────────────────────────────────────────────────────
class _MethodCard extends StatelessWidget {
  final DashboardStats stats;
  const _MethodCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final total = stats.qrCount + stats.manualCount;
    final qrPct = total > 0 ? stats.qrCount / total : 0.5;

    return _DashCard(
      title: 'Check-in Methods',
      icon: Icons.pie_chart_rounded,
      child: Column(children: [
        // QR row
        _MethodRow(
          icon: Icons.qr_code_scanner_rounded,
          label: 'QR Scan',
          count: stats.qrCount,
          fraction: qrPct.toDouble(),
          color: AppColors.primary,
        ),
        const SizedBox(height: 12),
        // Manual row
        _MethodRow(
          icon: Icons.keyboard_rounded,
          label: 'Manual ID',
          count: stats.manualCount,
          fraction: total > 0 ? stats.manualCount / total : 0.5,
          color: AppColors.accent,
        ),
      ]),
    );
  }
}

class _MethodRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final double fraction;
  final Color color;
  const _MethodRow({required this.icon, required this.label,
      required this.count, required this.fraction, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontFamily: 'Poppins',
            fontSize: 13, color: AppColors.textPrimary)),
        const Spacer(),
        Text('$count', style: TextStyle(fontFamily: 'Poppins',
            fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: fraction.clamp(0.0, 1.0),
          minHeight: 8,
          backgroundColor: color.withValues(alpha: 0.15),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────
// Hourly Bar Chart
// ─────────────────────────────────────────────────────────────
class _HourlyChart extends StatelessWidget {
  final List<int> buckets;
  final int peak;
  const _HourlyChart({required this.buckets, required this.peak});

  @override
  Widget build(BuildContext context) {
    final maxY = buckets.reduce((a, b) => a > b ? a : b).toDouble();
    final now  = DateTime.now().hour;

    return _DashCard(
      title: "Today's Check-in Activity",
      icon: Icons.bar_chart_rounded,
      child: SizedBox(
        height: 160,
        child: BarChart(BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY < 4 ? 4 : maxY + 2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceVariant,
              getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                '${group.x}:00\n',
                const TextStyle(fontFamily: 'Poppins',
                    color: AppColors.textSecondary, fontSize: 10),
                children: [TextSpan(
                  text: '${rod.toY.toInt()} check-ins',
                  style: const TextStyle(fontFamily: 'Poppins',
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600, fontSize: 11),
                )],
              ),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 24,
              getTitlesWidget: (v, _) => Text('${v.toInt()}',
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontSize: 9, color: AppColors.textHint)),
            )),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 20,
              interval: 4,
              getTitlesWidget: (v, _) {
                final h = v.toInt();
                if (h % 4 != 0) return const SizedBox.shrink();
                return Text('${h}h', style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 9,
                    color: AppColors.textHint));
              },
            )),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
                color: AppColors.glassBorder, strokeWidth: 0.5),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(24, (i) {
            final isPeak    = i == peak && buckets[i] > 0;
            final isCurrent = i == now;
            final color = isPeak
                ? AppColors.warning
                : isCurrent
                    ? AppColors.accent
                    : AppColors.primary;
            return BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: buckets[i].toDouble(),
                color: color,
                width: 6,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: maxY < 4 ? 4 : maxY + 2,
                  color: AppColors.glassBorder.withValues(alpha: 0.3),
                ),
              ),
            ]);
          }),
        )),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Recent Activity Feed
// ─────────────────────────────────────────────────────────────
class _RecentActivity extends StatelessWidget {
  final List<RecentEntry> logs;
  const _RecentActivity({required this.logs});

  @override
  Widget build(BuildContext context) {
    return _DashCard(
      title: 'Recent Activity',
      icon: Icons.history_rounded,
      child: logs.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No activity yet',
                    style: TextStyle(fontFamily: 'Poppins',
                        color: AppColors.textHint, fontSize: 13)),
              ))
          : Column(
              children: logs.asMap().entries.map((e) {
                final delay = (e.key * 40).ms;
                return _ActivityTile(entry: e.value)
                    .animate()
                    .fadeIn(delay: delay, duration: 300.ms)
                    .slideX(begin: 0.05, delay: delay);
              }).toList(),
            ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final RecentEntry entry;
  const _ActivityTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color  = entry.isDuplicate ? AppColors.warning : AppColors.success;
    final icon   = entry.method == 'qr'
        ? Icons.qr_code_rounded : Icons.keyboard_rounded;
    final time   = DateFormat('hh:mm a').format(entry.timestamp);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.participantName,
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            Text('ID: ${entry.studentId}',
                style: const TextStyle(fontFamily: 'Poppins',
                    fontSize: 11, color: AppColors.textSecondary)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(time,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 11, color: AppColors.textHint)),
          const SizedBox(height: 3),
          if (entry.isDuplicate)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('DUP',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 9, fontWeight: FontWeight.w700,
                      color: AppColors.warning)),
            ),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Shared card wrapper
// ─────────────────────────────────────────────────────────────
class _DashCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _DashCard({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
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
}

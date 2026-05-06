// lib/presentation/screens/checkin/checkin_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/usecases/checkin/process_checkin_usecase.dart';
import '../../providers/app_providers.dart';

class CheckinScreen extends ConsumerStatefulWidget {
  final String eventId;
  const CheckinScreen({super.key, required this.eventId});

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends ConsumerState<CheckinScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MobileScannerController _scannerCtrl = MobileScannerController();
  final _studentIdCtrl = TextEditingController();
  bool _scanning = true;
  bool _processing = false;
  DateTime? _lastScan;
  CheckinOutcome? _lastOutcome;
  Timer? _outcomeTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scannerCtrl.dispose();
    _studentIdCtrl.dispose();
    _outcomeTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleQrDetect(BarcodeCapture capture) async {
    if (_processing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final now = DateTime.now();
    if (_lastScan != null &&
        now.difference(_lastScan!).inMilliseconds <
            AppConstants.qrScanCooldownMs) return;
    _lastScan = now;

    setState(() => _processing = true);
    await _scannerCtrl.stop();

    final outcome = await ref
        .read(processCheckinUseCaseProvider)
        .byQr(barcode!.rawValue!, widget.eventId);

    _showOutcome(outcome);
    setState(() => _processing = false);

    // Resume scanning after 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    if (mounted && _scanning) await _scannerCtrl.start();
  }

  Future<void> _handleManualCheckin() async {
    final sid = _studentIdCtrl.text.trim();
    if (sid.isEmpty) return;
    setState(() => _processing = true);

    final outcome = await ref
        .read(processCheckinUseCaseProvider)
        .byStudentId(sid, widget.eventId);

    _showOutcome(outcome);
    _studentIdCtrl.clear();
    setState(() => _processing = false);
  }

  void _showOutcome(CheckinOutcome outcome) {
    HapticFeedback.mediumImpact();
    setState(() => _lastOutcome = outcome);
    _outcomeTimer?.cancel();
    _outcomeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _lastOutcome = null);
    });
    ref.read(eventsProvider.notifier).load(); // refresh counts
  }

  Color _outcomeColor(CheckinResult r) {
    switch (r) {
      case CheckinResult.success:
        return AppColors.success;
      case CheckinResult.duplicate:
        return AppColors.warning;
      case CheckinResult.notFound:
      case CheckinResult.capacityFull:
      case CheckinResult.eventNotActive:
        return AppColors.error;
    }
  }

  IconData _outcomeIcon(CheckinResult r) {
    switch (r) {
      case CheckinResult.success:
        return Icons.check_circle_rounded;
      case CheckinResult.duplicate:
        return Icons.warning_rounded;
      default:
        return Icons.cancel_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(selectedEventProvider(widget.eventId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-in'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textHint,
          labelStyle: const TextStyle(
              fontFamily: 'Poppins', fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner_rounded), text: 'QR Scan'),
            Tab(icon: Icon(Icons.keyboard_rounded), text: 'Manual'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Event info bar
          eventAsync.when(
            data: (event) => event != null
                ? _EventInfoBar(
                    name: event.name,
                    checkedIn: event.checkedInCount,
                    capacity: event.maxCapacity,
                  )
                : const SizedBox(),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox(),
          ),

          // Outcome feedback overlay
          if (_lastOutcome != null)
            _OutcomeBanner(
              outcome: _lastOutcome!,
              color: _outcomeColor(_lastOutcome!.result),
              icon: _outcomeIcon(_lastOutcome!.result),
            ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.3, end: 0),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // QR Tab
                _QrScanTab(
                  controller: _scannerCtrl,
                  processing: _processing,
                  onDetect: _handleQrDetect,
                ),
                // Manual Tab
                _ManualCheckinTab(
                  controller: _studentIdCtrl,
                  processing: _processing,
                  onSubmit: _handleManualCheckin,
                  eventId: widget.eventId,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventInfoBar extends StatelessWidget {
  final String name;
  final int checkedIn;
  final int capacity;
  const _EventInfoBar(
      {required this.name, required this.checkedIn, required this.capacity});

  @override
  Widget build(BuildContext context) {
    final occ = capacity > 0 ? checkedIn / capacity : 0.0;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$checkedIn / $capacity',
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutcomeBanner extends StatelessWidget {
  final CheckinOutcome outcome;
  final Color color;
  final IconData icon;
  const _OutcomeBanner(
      {required this.outcome, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: color.withOpacity(0.15),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  outcome.message,
                  style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: color,
                      fontSize: 13),
                ),
                if (outcome.participant != null)
                  Text(
                    outcome.participant!.department.isNotEmpty
                        ? outcome.participant!.department
                        : outcome.participant!.email,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textSecondary,
                        fontSize: 11),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QrScanTab extends StatelessWidget {
  final MobileScannerController controller;
  final bool processing;
  final void Function(BarcodeCapture) onDetect;

  const _QrScanTab({
    required this.controller,
    required this.processing,
    required this.onDetect,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MobileScanner(
          controller: controller,
          onDetect: onDetect,
        ),
        // Scan overlay
        Center(
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 3),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        if (processing)
          Container(
            color: Colors.black54,
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          ),
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: const Center(
            child: Text(
              'Point camera at participant QR code',
              style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white70,
                  fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}

class _ManualCheckinTab extends ConsumerWidget {
  final TextEditingController controller;
  final bool processing;
  final VoidCallback onSubmit;
  final String eventId;

  const _ManualCheckinTab({
    required this.controller,
    required this.processing,
    required this.onSubmit,
    required this.eventId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const Text(
            'Enter Student / Employee ID',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Type the unique identifier to manually check in a participant.',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          TextFormField(
            controller: controller,
            style: const TextStyle(
                color: AppColors.textPrimary, fontFamily: 'Poppins'),
            decoration: const InputDecoration(
              labelText: 'Student / Employee ID',
              prefixIcon: Icon(Icons.badge_outlined,
                  color: AppColors.textSecondary, size: 20),
            ),
            onFieldSubmitted: (_) => onSubmit(),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: processing ? null : onSubmit,
              icon: processing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.how_to_reg_rounded),
              label: const Text('Check In',
                  style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 40),
          const Divider(color: AppColors.glassBorder),
          const SizedBox(height: 20),
          const Text(
            'Search & Quick Check-in',
            style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
            style: const TextStyle(
                color: AppColors.textPrimary, fontFamily: 'Poppins'),
            decoration: const InputDecoration(
              hintText: 'Search by name, ID, department…',
              prefixIcon: Icon(Icons.search_rounded,
                  color: AppColors.textSecondary, size: 20),
            ),
          ),
          const SizedBox(height: 12),
          _ParticipantSearchList(eventId: eventId),
        ],
      ),
    );
  }
}

class _ParticipantSearchList extends ConsumerWidget {
  final String eventId;
  const _ParticipantSearchList({required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(filteredParticipantsProvider(eventId));
    return listAsync.when(
      data: (participants) {
        if (participants.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No participants found',
                  style: TextStyle(
                      fontFamily: 'Poppins', color: AppColors.textHint)),
            ),
          );
        }
        return Column(
          children: participants.take(10).map((p) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: p.isCheckedIn
                    ? AppColors.success.withOpacity(0.2)
                    : AppColors.primary.withOpacity(0.15),
                child: Icon(
                  p.isCheckedIn ? Icons.check_rounded : Icons.person_outline_rounded,
                  size: 18,
                  color: p.isCheckedIn ? AppColors.success : AppColors.primary,
                ),
              ),
              title: Text(
                p.name,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary),
              ),
              subtitle: Text(
                '${p.studentId} • ${p.department}',
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textSecondary),
              ),
              trailing: p.isCheckedIn
                  ? const Text('Checked In',
                      style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.success))
                  : TextButton(
                      onPressed: () async {
                        final outcome = await ref
                            .read(processCheckinUseCaseProvider)
                            .byStudentId(p.studentId, eventId);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(outcome.message)),
                          );
                        }
                      },
                      child: const Text('Check In',
                          style: TextStyle(
                              fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
                    ),
            );
          }).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
    );
  }
}

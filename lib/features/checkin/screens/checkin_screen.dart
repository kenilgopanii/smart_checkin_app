// lib/features/checkin/screens/checkin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/checkin_provider.dart';
import '../../../core/theme/app_theme.dart';

class CheckinScreen extends ConsumerStatefulWidget {
  final String eventId;
  final String eventName;

  const CheckinScreen({
    super.key,
    required this.eventId,
    this.eventName = 'Event',
  });

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends ConsumerState<CheckinScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _manualCtrl = TextEditingController();
  final _manualKey  = GlobalKey<FormState>();
  MobileScannerController? _scanCtrl;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _scanCtrl = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
    _tabs.addListener(() {
      if (_tabs.index == 0) {
        ref.read(checkinProvider(widget.eventId).notifier).resumeScanner();
      } else {
        ref.read(checkinProvider(widget.eventId).notifier).pauseScanner();
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _manualCtrl.dispose();
    _scanCtrl?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null) return;
    ref.read(checkinProvider(widget.eventId).notifier).processQr(code);
  }

  Future<void> _onManualSubmit() async {
    FocusScope.of(context).unfocus();
    if (!(_manualKey.currentState?.validate() ?? false)) return;
    await ref
        .read(checkinProvider(widget.eventId).notifier)
        .processManual(_manualCtrl.text);
  }

  void _reset() {
    _manualCtrl.clear();
    ref.read(checkinProvider(widget.eventId).notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(checkinProvider(widget.eventId));

    // Show result dialog when outcome changes
    ref.listen(checkinProvider(widget.eventId), (prev, next) {
      if (prev?.result.outcome == next.result.outcome) return;
      if (next.result.outcome != CheckinOutcome.idle &&
          next.result.outcome != CheckinOutcome.loading) {
        _showResultDialog(next.result);
        HapticFeedback.mediumImpact();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(state),
      body: Column(children: [
        _CapacityBar(
          checked: state.totalCheckins,
          max: state.maxCapacity,
          occupancy: state.occupancy,
        ),
        _buildTabBar(),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _QrTab(
                state:   state,
                scanCtrl: _scanCtrl!,
                onDetect: _onDetect,
                onReset:  _reset,
              ),
              _ManualTab(
                state:      state,
                controller: _manualCtrl,
                formKey:    _manualKey,
                onSubmit:   _onManualSubmit,
                onReset:    _reset,
              ),
            ],
          ),
        ),
      ]),
    );
  }

  AppBar _buildAppBar(CheckinState state) => AppBar(
    backgroundColor: AppColors.background,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded,
          color: AppColors.textPrimary, size: 20),
      onPressed: () => Navigator.of(context).pop(),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text('Check-in',
            style: TextStyle(fontFamily: 'Poppins',
                fontWeight: FontWeight.w700, fontSize: 17,
                color: AppColors.textPrimary)),
        Text(widget.eventName,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    ),
    actions: [
      Container(
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Text('${state.totalCheckins}/${state.maxCapacity}',
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 12, fontWeight: FontWeight.w600,
                color: AppColors.primary)),
      ),
    ],
  );

  Widget _buildTabBar() => Container(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    decoration: BoxDecoration(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(14),
    ),
    child: TabBar(
      controller: _tabs,
      indicator: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(fontFamily: 'Poppins',
          fontWeight: FontWeight.w600, fontSize: 13),
      unselectedLabelStyle: const TextStyle(fontFamily: 'Poppins',
          fontWeight: FontWeight.w400, fontSize: 13),
      labelColor: Colors.white,
      unselectedLabelColor: AppColors.textSecondary,
      tabs: const [
        Tab(icon: Icon(Icons.qr_code_scanner_rounded, size: 18), text: 'QR Scan'),
        Tab(icon: Icon(Icons.keyboard_rounded, size: 18), text: 'Manual ID'),
      ],
    ),
  );

  // ── Result dialog ────────────────────────────────────────────
  void _showResultDialog(CheckinResult result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ResultDialog(result: result, onContinue: _reset),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// QR Tab
// ─────────────────────────────────────────────────────────────
class _QrTab extends StatelessWidget {
  final CheckinState state;
  final MobileScannerController scanCtrl;
  final void Function(BarcodeCapture) onDetect;
  final VoidCallback onReset;

  const _QrTab({
    required this.state,
    required this.scanCtrl,
    required this.onDetect,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        const SizedBox(height: 8),
        const Text('Point camera at participant QR code',
            style: TextStyle(fontFamily: 'Poppins',
                fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 16),

        // Scanner viewport
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(fit: StackFit.expand, children: [
              // Camera feed
              MobileScanner(
                controller: scanCtrl,
                onDetect: state.scannerActive ? onDetect : (_) {},
              ),

              // Overlay frame
              _ScanOverlay(isActive: state.scannerActive),

              // Loading overlay
              if (state.result.outcome == CheckinOutcome.loading)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
            ]),
          ),
        ),

        const SizedBox(height: 16),

        // Instructions row
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _InfoChip(icon: Icons.timer_rounded,
              label: 'Auto-resets after each scan'),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Manual Tab
// ─────────────────────────────────────────────────────────────
class _ManualTab extends StatelessWidget {
  final CheckinState state;
  final TextEditingController controller;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSubmit;
  final VoidCallback onReset;

  const _ManualTab({
    required this.state,
    required this.controller,
    required this.formKey,
    required this.onSubmit,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 8),

          // Icon banner
          Center(
            child: Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF9C88FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.badge_rounded, color: Colors.white, size: 36),
            ),
          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),

          const SizedBox(height: 20),
          const Center(
            child: Text('Enter Participant ID',
                style: TextStyle(fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700, fontSize: 20,
                    color: AppColors.textPrimary)),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text('Student roll number or employee ID',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 13, color: AppColors.textSecondary)),
          ),

          const SizedBox(height: 32),

          // Input field
          TextFormField(
            controller: controller,
            autofocus: false,
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 20, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary, letterSpacing: 4),
            textAlign: TextAlign.center,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Please enter a participant ID';
              if (v.trim().length < 2) return 'ID is too short';
              return null;
            },
            decoration: InputDecoration(
              hintText: 'e.g. CS2021001',
              hintStyle: const TextStyle(fontFamily: 'Poppins',
                  color: AppColors.textHint, fontSize: 15,
                  letterSpacing: 1, fontWeight: FontWeight.w400),
              prefixIcon: const Icon(Icons.person_search_rounded,
                  color: AppColors.primary, size: 22),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded,
                          color: AppColors.textHint, size: 18),
                      onPressed: controller.clear,
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.glassBorder)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.glassBorder, width: 0.8)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2)),
              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.error)),
              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
            ),
            onFieldSubmitted: (_) => onSubmit(),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 24),

          // Check-in button
          SizedBox(
            width: double.infinity, height: 54,
            child: ElevatedButton(
              onPressed: state.result.outcome == CheckinOutcome.loading
                  ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: state.result.outcome == CheckinOutcome.loading
                  ? const SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.how_to_reg_rounded,
                            color: Colors.white, size: 22),
                        SizedBox(width: 10),
                        Text('Check In',
                            style: TextStyle(fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700, fontSize: 16,
                                color: Colors.white)),
                      ],
                    ),
            ),
          ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.2),

          const SizedBox(height: 20),

          // Quick-entry hint
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.25)),
            ),
            child: const Row(children: [
              Icon(Icons.info_outline_rounded, color: AppColors.info, size: 16),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Works offline — data is stored locally and synced when connected.',
                  style: TextStyle(fontFamily: 'Poppins',
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ]),
          ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Capacity bar
// ─────────────────────────────────────────────────────────────
class _CapacityBar extends StatelessWidget {
  final int checked;
  final int max;
  final double occupancy;
  const _CapacityBar({required this.checked, required this.max, required this.occupancy});

  Color get _color {
    if (occupancy >= 0.90) return AppColors.error;
    if (occupancy >= 0.75) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    if (max == 0) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Occupancy',
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 12, color: AppColors.textSecondary)),
          Row(children: [
            Container(width: 8, height: 8,
                decoration: BoxDecoration(color: _color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text('$checked / $max',
                style: TextStyle(fontFamily: 'Poppins',
                    fontSize: 12, fontWeight: FontWeight.w600, color: _color)),
          ]),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: occupancy.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.glassBorder,
            valueColor: AlwaysStoppedAnimation<Color>(_color),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Scanner overlay
// ─────────────────────────────────────────────────────────────
class _ScanOverlay extends StatelessWidget {
  final bool isActive;
  const _ScanOverlay({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _OverlayPainter(isActive: isActive));
  }
}

class _OverlayPainter extends CustomPainter {
  final bool isActive;
  _OverlayPainter({required this.isActive});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const side = 220.0;
    final rect = Rect.fromCenter(center: center, width: side, height: side);

    // Dark overlay
    final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.5);
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, overlayPaint);

    // Viewfinder border
    final borderPaint = Paint()
      ..color = isActive ? AppColors.primary : AppColors.textHint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)), borderPaint);

    // Corner accents
    const len = 24.0;
    final cPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final l = rect.left; final r = rect.right;
    final t = rect.top;  final b = rect.bottom;

    for (final pts in [
      [Offset(l, t + len), Offset(l, t), Offset(l + len, t)],
      [Offset(r - len, t), Offset(r, t), Offset(r, t + len)],
      [Offset(l, b - len), Offset(l, b), Offset(l + len, b)],
      [Offset(r - len, b), Offset(r, b), Offset(r, b - len)],
    ]) {
      final p = Path()..moveTo(pts[0].dx, pts[0].dy)
        ..lineTo(pts[1].dx, pts[1].dy)
        ..lineTo(pts[2].dx, pts[2].dy);
      canvas.drawPath(p, cPaint);
    }
  }

  @override
  bool shouldRepaint(_OverlayPainter old) => old.isActive != isActive;
}

// ─────────────────────────────────────────────────────────────
// Result Dialog
// ─────────────────────────────────────────────────────────────
class _ResultDialog extends StatelessWidget {
  final CheckinResult result;
  final VoidCallback onContinue;

  const _ResultDialog({required this.result, required this.onContinue});

  _DialogConfig get _config => switch (result.outcome) {
    CheckinOutcome.success       => const _DialogConfig(
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        title: 'Checked In!',
        label: 'Continue'),
    CheckinOutcome.duplicate     => const _DialogConfig(
        icon: Icons.warning_amber_rounded,
        color: AppColors.warning,
        title: 'Already Checked In',
        label: 'Got it'),
    CheckinOutcome.notFound      => const _DialogConfig(
        icon: Icons.search_off_rounded,
        color: AppColors.error,
        title: 'Not Found',
        label: 'Try Again'),
    CheckinOutcome.capacityFull  => const _DialogConfig(
        icon: Icons.block_rounded,
        color: AppColors.error,
        title: 'Event Full',
        label: 'Close'),
    CheckinOutcome.eventInactive => const _DialogConfig(
        icon: Icons.event_busy_rounded,
        color: AppColors.error,
        title: 'Event Inactive',
        label: 'Close'),
    _ => const _DialogConfig(
        icon: Icons.info_rounded,
        color: AppColors.info,
        title: 'Info',
        label: 'OK'),
  };

  @override
  Widget build(BuildContext context) {
    final cfg = _config;
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Icon
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: cfg.color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(cfg.icon, color: cfg.color, size: 40),
          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),

          const SizedBox(height: 20),

          // Title
          Text(cfg.title,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700, fontSize: 20,
                  color: AppColors.textPrimary)),

          const SizedBox(height: 10),

          // Message
          Text(result.message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Poppins',
                  fontSize: 14, color: AppColors.textSecondary)),

          // Participant details
          if (result.participantName != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cfg.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cfg.color.withValues(alpha: 0.25)),
              ),
              child: Column(children: [
                _DetailRow(
                    icon: Icons.person_rounded,
                    label: 'Name',
                    value: result.participantName!),
                if (result.studentId != null)
                  _DetailRow(
                      icon: Icons.badge_rounded,
                      label: 'ID',
                      value: result.studentId!),
                if (result.method != null)
                  _DetailRow(
                      icon: result.method == 'qr'
                          ? Icons.qr_code_rounded
                          : Icons.keyboard_rounded,
                      label: 'Method',
                      value: result.method!.toUpperCase()),
              ]),
            ),
          ],

          const SizedBox(height: 24),

          // Button
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onContinue();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cfg.color,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(cfg.label,
                  style: const TextStyle(fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700, fontSize: 15,
                      color: Colors.white)),
            ),
          ),
        ]),
      ),
    ).animate().fadeIn(duration: 250.ms).scale(
        begin: const Offset(0.85, 0.85), duration: 300.ms,
        curve: Curves.easeOutBack);
  }
}

class _DialogConfig {
  final IconData icon;
  final Color color;
  final String title;
  final String label;
  const _DialogConfig({required this.icon, required this.color,
      required this.title, required this.label});
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      Icon(icon, size: 14, color: AppColors.textSecondary),
      const SizedBox(width: 8),
      Text('$label: ',
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 12, color: AppColors.textSecondary)),
      Expanded(
        child: Text(value,
            style: const TextStyle(fontFamily: 'Poppins',
                fontSize: 12, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
      ),
    ]),
  );
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.glassBorder, width: 0.5),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: AppColors.textSecondary),
      const SizedBox(width: 6),
      Text(label,
          style: const TextStyle(fontFamily: 'Poppins',
              fontSize: 11, color: AppColors.textSecondary)),
    ]),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:ui';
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
  final _manualKey = GlobalKey<FormState>();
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(checkinProvider(widget.eventId));

    ref.listen(checkinProvider(widget.eventId), (prev, next) {
      if (prev?.result.outcome == next.result.outcome) return;
      if (next.result.outcome != CheckinOutcome.idle &&
          next.result.outcome != CheckinOutcome.loading) {
        _showResultOverlay(next.result);
        HapticFeedback.heavyImpact();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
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
                _CapacityIndicator(
                  checked: state.totalCheckins,
                  max: state.maxCapacity,
                  occupancy: state.occupancy,
                ).animate().fade(duration: 400.ms).slideY(begin: -0.2),
                
                _buildModernTabBar(),
                
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      _buildQrScanner(state),
                      _buildManualEntry(state),
                    ],
                  ),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Participant Entry Control',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.wifi, color: AppColors.primary, size: 14),
                SizedBox(width: 4),
                Text(
                  'OFFLINE',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildModernTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TabBar(
        controller: _tabs,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withOpacity(0.4),
        labelStyle: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 13),
        tabs: const [
          Tab(text: 'QR SCANNER'),
          Tab(text: 'MANUAL ENTRY'),
        ],
      ),
    ).animate().fade(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildQrScanner(CheckinState state) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          MobileScanner(
            controller: _scanCtrl,
            onDetect: _onDetect,
          ),
          // Scanner Overlay
          CustomPaint(
            painter: _ScannerOverlayPainter(),
            child: Container(),
          ),
          // Loading Overlay
          if (state.result.outcome == CheckinOutcome.loading)
            Container(
              color: Colors.black.withOpacity(0.6),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Align QR code within the frame',
                  style: TextStyle(color: Colors.white70, fontSize: 12, fontFamily: 'Poppins'),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().scale(delay: 300.ms, duration: 500.ms, curve: Curves.easeOutBack);
  }

  Widget _buildManualEntry(CheckinState state) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _manualKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter Participant ID',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Validate participants manually using their unique student or registration ID.',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, fontFamily: 'Poppins'),
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: TextFormField(
                controller: _manualCtrl,
                style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
                decoration: InputDecoration(
                  hintText: 'Enter ID Number',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                  prefixIcon: const Icon(Icons.badge_outlined, color: AppColors.primary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(20),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'ID is required' : null,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: state.result.outcome == CheckinOutcome.loading ? null : _onManualSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 8,
                shadowColor: AppColors.primary.withOpacity(0.4),
              ),
              child: state.result.outcome == CheckinOutcome.loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('VALIDATE ENTRY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.2)),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  void _showResultOverlay(CheckinResult result) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.8),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        final bool isSuccess = result.outcome == CheckinOutcome.success;
        final Color color = isSuccess ? AppColors.success : AppColors.error;
        final IconData icon = isSuccess ? Icons.check_circle_rounded : Icons.error_rounded;

        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: color.withOpacity(0.3), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 80).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 24),
                  Text(
                    isSuccess ? 'CHECK-IN SUCCESS' : 'ACCESS DENIED',
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    result.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 15, fontFamily: 'Poppins'),
                  ),
                  if (result.participantName != null) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person, color: AppColors.primary, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              result.participantName!,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.white.withOpacity(0.05),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('DISMISS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: anim1, child: child),
        );
      },
    );
  }
}

class _CapacityIndicator extends StatelessWidget {
  final int checked;
  final int max;
  final double occupancy;

  const _CapacityIndicator({required this.checked, required this.max, required this.occupancy});

  @override
  Widget build(BuildContext context) {
    final bool isFull = occupancy >= 1.0;
    final Color color = isFull ? AppColors.error : occupancy > 0.8 ? AppColors.warning : AppColors.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Attendance', style: TextStyle(color: Colors.white54, fontSize: 12, fontFamily: 'Poppins')),
                  Row(
                    children: [
                      Text('$checked', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      Text(' / $max', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16)),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(occupancy * 100).toStringAsFixed(1)}%',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: occupancy,
              backgroundColor: Colors.white.withOpacity(0.05),
              color: color,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final width = size.width * 0.7;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: width,
      height: width,
    );

    // Draw background with hole
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(20)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);

    // Draw corners
    final linePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const cornerLength = 30.0;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));

    // Top Left
    canvas.drawLine(Offset(rrect.left, rrect.top + cornerLength), Offset(rrect.left, rrect.top), linePaint);
    canvas.drawLine(Offset(rrect.left, rrect.top), Offset(rrect.left + cornerLength, rrect.top), linePaint);

    // Top Right
    canvas.drawLine(Offset(rrect.right - cornerLength, rrect.top), Offset(rrect.right, rrect.top), linePaint);
    canvas.drawLine(Offset(rrect.right, rrect.top), Offset(rrect.right, rrect.top + cornerLength), linePaint);

    // Bottom Left
    canvas.drawLine(Offset(rrect.left, rrect.bottom - cornerLength), Offset(rrect.left, rrect.bottom), linePaint);
    canvas.drawLine(Offset(rrect.left, rrect.bottom), Offset(rrect.left + cornerLength, rrect.bottom), linePaint);

    // Bottom Right
    canvas.drawLine(Offset(rrect.right - cornerLength, rrect.bottom), Offset(rrect.right, rrect.bottom), linePaint);
    canvas.drawLine(Offset(rrect.right, rrect.bottom), Offset(rrect.right, rrect.bottom - cornerLength), linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

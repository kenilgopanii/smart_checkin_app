// lib/modules/qr_scanner/widgets/scanner_overlay.dart
//
// PURPOSE: The animated viewfinder overlay drawn on top of the
// camera feed. Provides visual feedback: pulsing border on standby,
// green flash on success, red flash on failure.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

enum ScannerState { idle, success, error }

class ScannerOverlay extends StatelessWidget {
  final ScannerState state;
  final double size;

  const ScannerOverlay({
    super.key,
    this.state = ScannerState.idle,
    this.size = 240,
  });

  Color get _borderColor => switch (state) {
        ScannerState.success => const Color(0xFF4CAF50),
        ScannerState.error   => const Color(0xFFFF5252),
        ScannerState.idle    => const Color(0xFF6C63FF),
      };

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Dark overlay with transparent scan window
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: 0.55),
            BlendMode.srcOut,
          ),
          child: Stack(
            children: [
              Container(color: Colors.transparent),
              Center(
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Viewfinder border
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            border: Border.all(color: _borderColor, width: 3),
            borderRadius: BorderRadius.circular(20),
          ),
        )
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1800.ms, color: _borderColor.withValues(alpha: 0.4)),

        // Corner brackets
        ..._buildCorners(size, _borderColor),

        // Label
        Positioned(
          bottom: MediaQuery.of(context).size.height * 0.12,
          child: Text(
            state == ScannerState.idle
                ? 'Align QR code within the frame'
                : state == ScannerState.success
                    ? '✓ Scan successful'
                    : '✗ Scan failed',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: state == ScannerState.idle ? Colors.white70 : _borderColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCorners(double size, Color color) {
    const len = 28.0;
    const thick = 4.0;
    final r = size / 2;
    return [
      _corner(top: -r, left: -r, h: len, v: len, color: color),
      _corner(top: -r, right: -r, h: len, v: len, color: color),
      _corner(bottom: -r, left: -r, h: len, v: len, color: color),
      _corner(bottom: -r, right: -r, h: len, v: len, color: color),
    ];
  }

  Widget _corner({
    double? top, double? bottom, double? left, double? right,
    required double h, required double v, required Color color,
  }) {
    return Positioned(
      top: top, bottom: bottom, left: left, right: right,
      child: CustomPaint(
        size: Size(h, v),
        painter: _CornerPainter(color: color, top: top != null, left: left != null),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final bool top;
  final bool left;
  _CornerPainter({required this.color, required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 4..style = PaintingStyle.stroke;
    final h = size.width;
    final v = size.height;
    if (top && left) {
      canvas.drawLine(Offset.zero, Offset(h, 0), paint);
      canvas.drawLine(Offset.zero, Offset(0, v), paint);
    } else if (top && !left) {
      canvas.drawLine(Offset(0, 0), Offset(-h, 0), paint);
      canvas.drawLine(Offset(0, 0), Offset(0, v), paint);
    } else if (!top && left) {
      canvas.drawLine(Offset(0, 0), Offset(h, 0), paint);
      canvas.drawLine(Offset(0, 0), Offset(0, -v), paint);
    } else {
      canvas.drawLine(Offset(0, 0), Offset(-h, 0), paint);
      canvas.drawLine(Offset(0, 0), Offset(0, -v), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

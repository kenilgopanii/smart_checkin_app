// lib/modules/qr_scanner/services/qr_service.dart
//
// PURPOSE: Wraps the mobile_scanner package and adds:
//   - Scan cooldown to prevent duplicate reads in rapid succession
//   - QR payload generation for new participants
//   - QR payload validation logic
//
// Used by: CheckinScreen (QR tab) and any future QR generation screen.

import 'dart:async';
import 'package:uuid/uuid.dart';

class QrService {
  static const int _cooldownMs = 1500;

  final _uuid = const Uuid();
  DateTime? _lastScan;

  // ── Generate a unique QR payload for a new participant ────────
  // Format: 'CHECKIN:{eventId}:{participantUuid}'
  String generatePayload(String eventId) {
    return 'CHECKIN:$eventId:${_uuid.v4()}';
  }

  // ── Parse a scanned QR payload ────────────────────────────────
  // Returns null if the format is invalid.
  QrPayload? parsePayload(String raw) {
    if (!raw.startsWith('CHECKIN:')) return null;
    final parts = raw.split(':');
    if (parts.length < 3) return null;
    return QrPayload(eventId: parts[1], participantToken: parts[2]);
  }

  // ── Cooldown guard ────────────────────────────────────────────
  // Returns true if enough time has passed since the last scan.
  // Prevents the scanner from firing the same QR multiple times.
  bool canProcessScan() {
    final now = DateTime.now();
    if (_lastScan != null &&
        now.difference(_lastScan!).inMilliseconds < _cooldownMs) {
      return false;
    }
    _lastScan = now;
    return true;
  }

  // ── Reset cooldown (e.g. when resuming after outcome display) ──
  void resetCooldown() => _lastScan = null;
}

class QrPayload {
  final String eventId;
  final String participantToken;
  const QrPayload({required this.eventId, required this.participantToken});
}

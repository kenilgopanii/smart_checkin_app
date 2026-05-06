// lib/database/schema/db_schema.dart
//
// PURPOSE: Documents the full Hive database schema in one place.
// Serves as living documentation — any schema change requires
// updating this file AND the associated model class.

/// ─── SCHEMA DOCUMENTATION ───────────────────────────────────────
///
/// BOX: events_box  (typeId: 0)
/// ┌─────────────────┬────────────────┬───────────────────────────┐
/// │ Field           │ Type           │ Description               │
/// ├─────────────────┼────────────────┼───────────────────────────┤
/// │ id              │ String         │ UUID v4 primary key        │
/// │ name            │ String         │ Event title               │
/// │ description     │ String         │ Full description          │
/// │ venue           │ String         │ Physical location         │
/// │ organizerName   │ String         │ Event admin name          │
/// │ startTime       │ DateTime       │ Scheduled start           │
/// │ endTime         │ DateTime       │ Scheduled end             │
/// │ maxCapacity     │ int            │ Hard cap on attendance    │
/// │ checkedInCount  │ int            │ Running total             │
/// │ status          │ String         │ upcoming/active/done      │
/// │ isOfflineCreated│ bool           │ Created without internet  │
/// │ createdAt       │ DateTime       │ Record creation time      │
/// │ firebaseId      │ String?        │ Cloud sync reference      │
/// └─────────────────┴────────────────┴───────────────────────────┘
///
/// BOX: participants_box  (typeId: 1)
/// ┌─────────────────┬────────────────┬───────────────────────────┐
/// │ id              │ String         │ UUID v4                   │
/// │ eventId         │ String         │ FK → events_box           │
/// │ name            │ String         │ Full name                 │
/// │ email           │ String         │ Email address             │
/// │ phone           │ String         │ Phone (optional)          │
/// │ studentId       │ String         │ Unique student/emp ID     │
/// │ department      │ String         │ Dept / faculty            │
/// │ qrCode          │ String         │ Unique QR payload (UUID)  │
/// │ isCheckedIn     │ bool           │ Check-in status           │
/// │ checkinTime     │ DateTime?      │ When checked in           │
/// │ checkinMethod   │ String?        │ 'qr' | 'manual'           │
/// └─────────────────┴────────────────┴───────────────────────────┘
///
/// BOX: checkins_box  (typeId: 2)
/// ┌─────────────────┬────────────────┬───────────────────────────┐
/// │ id              │ String         │ UUID v4 log entry         │
/// │ eventId         │ String         │ FK → events_box           │
/// │ participantId   │ String         │ FK → participants_box     │
/// │ participantName │ String         │ Denormalised for speed    │
/// │ studentId       │ String         │ Denormalised for search   │
/// │ method          │ String         │ 'qr' | 'manual'           │
/// │ timestamp       │ DateTime       │ Exact check-in time       │
/// │ isDuplicate     │ bool           │ Already checked-in flag   │
/// │ isSynced        │ bool           │ Firebase upload status    │
/// └─────────────────┴────────────────┴───────────────────────────┘
///
/// BOX: sync_queue_box  (typeId: 3)
/// ┌─────────────────┬────────────────┬───────────────────────────┐
/// │ id              │ String         │ UUID v4                   │
/// │ entityType      │ String         │ 'event'|'participant'|... │
/// │ entityId        │ String         │ ID of the entity          │
/// │ operation       │ String         │ 'create'|'update'|'delete'│
/// │ payload         │ String (JSON)  │ Serialized entity data    │
/// │ createdAt       │ DateTime       │ When queued               │
/// │ retryCount      │ int            │ Failed sync attempts      │
/// └─────────────────┴────────────────┴───────────────────────────┘

class DbSchema {
  DbSchema._();
  // Constants used by adapters
  static const int eventTypeId       = 0;
  static const int participantTypeId = 1;
  static const int checkinLogTypeId  = 2;
  static const int syncItemTypeId    = 3;
}

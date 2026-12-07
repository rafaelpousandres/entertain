import 'package:flutter/material.dart';

import 'event.dart';

/// Mutable view of an event used by the form screen. Holds the editable
/// fields while the user is filling in / editing the form; converted to a
/// row payload at save time.
class EventDraft {
  EventDraft({
    required this.title,
    required this.type,
    required this.format,
    required this.guestCount,
    this.headcountMode = HeadcountMode.manual,
    this.eventDate,
    this.eventTime,
    this.locationName,
    this.notes,
    this.invitationText,
  });

  /// Defaults used when starting a new event from scratch. Decisions
  /// flagged at the start of spec 003: `lunch` / `seated` / 4 guests.
  factory EventDraft.empty() => EventDraft(
    title: '',
    type: EventType.lunch,
    format: EventFormat.seated,
    guestCount: 4,
  );

  factory EventDraft.fromEvent(Event event) => EventDraft(
    title: event.title,
    type: event.type,
    format: event.format,
    guestCount: event.guestCount,
    headcountMode: event.headcountMode,
    eventDate: event.eventDate,
    eventTime: event.eventTime,
    locationName: event.locationName,
    notes: event.notes,
    invitationText: event.invitationText,
  );

  String title;
  EventType type;
  EventFormat format;
  int guestCount;

  /// Spec 036 §A2. In [HeadcountMode.fromGuests] the [guestCount] sent is
  /// ignored: the database recomputes it from the guest list.
  HeadcountMode headcountMode;
  DateTime? eventDate;
  TimeOfDay? eventTime;
  String? locationName;
  String? notes;

  /// Spec 023 §1.6 — event-level invitation template; preserved on event edits
  /// (the event form doesn't touch it) and written by the invitation editor.
  String? invitationText;

  /// Build the row payload for `insert` / `update`. `group_id` is added by
  /// the repository to keep this struct UI-only.
  Map<String, dynamic> toRow() {
    return {
      'title': title.trim(),
      'type': type.wire,
      'format': format.wire,
      'event_date': eventDate == null ? null : formatDateForDb(eventDate!),
      'event_time': eventTime == null ? null : formatTimeForDb(eventTime!),
      'location_name': _nullIfBlank(locationName),
      'guest_count': guestCount,
      'headcount_mode': headcountMode.wire,
      'notes': _nullIfBlank(notes),
      'invitation_text': _nullIfBlank(invitationText),
    };
  }
}

String? _nullIfBlank(String? value) {
  if (value == null) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

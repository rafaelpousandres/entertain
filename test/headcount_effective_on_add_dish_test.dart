// Spec 036 §A2 — validation of 1.0.35 on iOS: after the confirmed guests change,
// the servings proposed when adding a dish must use the EFFECTIVE headcount
// (what the database recomputed), never a cached copy of the event.
import 'package:entertain/features/events/data/event.dart';
import 'package:entertain/features/events/data/event_guest.dart';
import 'package:entertain/features/events/data/events_providers.dart';
import 'package:entertain/features/events/data/events_repository.dart';
import 'package:entertain/features/events/data/serving_scale.dart';
import 'package:entertain/features/events/screens/guest_editor_screen.dart';
import 'package:entertain/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stands in for the database: adding a confirmed guest makes the next read of
/// the event return the recount, as the `event_guests_sync_headcount` trigger
/// does in `from_guests` mode.
class _ServerLikeEvents extends EventsRepository {
  _ServerLikeEvents(this.format)
    : super(
        SupabaseClient(
          'http://localhost',
          'test-anon-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  final EventFormat format;
  int guestCount = 4;
  int reads = 0;

  @override
  Future<Event> fetchEvent(String id) async {
    reads++;
    return Event(
      id: id,
      groupId: 'g1',
      title: 'Sopar',
      type: EventType.dinner,
      format: format,
      guestCount: guestCount,
      headcountMode: HeadcountMode.fromGuests,
      createdAt: DateTime(2026, 12, 6),
    );
  }

  @override
  Future<void> addEventGuest(
    String eventId, {
    required String name,
    String? phone,
    String? email,
    GuestState state = GuestState.pendent,
    bool dietVegetarian = false,
    bool dietVegan = false,
    bool dietGlutenFree = false,
    int companions = 0,
  }) async {
    if (state == GuestState.confirmat) guestCount += 1 + companions;
  }
}

void main() {
  testWidgets('confirmed guests change → the add-dish servings use the new '
      'effective headcount', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _ServerLikeEvents(EventFormat.seated);
    final container = ProviderContainer(
      overrides: [eventsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    // The event is read (and cached) before the guest list changes.
    expect((await container.read(eventByIdProvider('e1').future)).guestCount, 4);

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GuestEditorScreen(eventId: 'e1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // A confirmed guest with 2 companions: +3 people.
    await tester.enterText(find.byType(TextField).first, 'Anna');
    await tester.tap(find.text(l10n.guestStateConfirmed));
    await tester.pump();
    final plus = find.descendant(
      of: find.byKey(const ValueKey('guest-companions-stepper')),
      matching: find.byIcon(Icons.add),
    );
    await tester.tap(plus);
    await tester.pump();
    await tester.tap(plus);
    await tester.pump();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.check));
    await tester.pumpAndSettle();

    // What the add-dish servings step reads: the event, refetched.
    final event = await container.read(eventByIdProvider('e1').future);
    expect(event.guestCount, 7, reason: 'the cached event was not refreshed');
    expect(
      defaultEventDishServings(
        seated: event.format == EventFormat.seated,
        guestCount: event.guestCount,
        baseServings: 10,
      ),
      7,
    );
  });
}

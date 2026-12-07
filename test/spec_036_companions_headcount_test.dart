import 'dart:io';

import 'package:entertain/features/events/data/event.dart';
import 'package:entertain/features/events/data/event_draft.dart';
import 'package:entertain/features/events/data/event_guest.dart';
import 'package:entertain/features/events/data/events_providers.dart';
import 'package:entertain/features/events/data/events_repository.dart';
import 'package:entertain/features/events/data/guest_invitation.dart';
import 'package:entertain/features/events/screens/event_guests_view.dart';
import 'package:entertain/features/events/screens/guest_editor_screen.dart';
import 'package:entertain/features/events/summary/event_summary_data.dart';
import 'package:entertain/features/events/widgets/headcount_field.dart';
import 'package:entertain/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Spec 036 Block A — guest companions and the headcount derived from the
/// confirmed guests.

EventGuest _g(String name, GuestState state, {int companions = 0}) =>
    EventGuest(id: name, name: name, state: state, companions: companions);

Event _event({int guestCount = 8, HeadcountMode mode = HeadcountMode.manual}) =>
    Event(
      id: 'e1',
      groupId: 'g1',
      title: 'Festa',
      type: EventType.dinner,
      format: EventFormat.seated,
      guestCount: guestCount,
      headcountMode: mode,
      createdAt: DateTime(2026, 1, 1),
    );

SupabaseClient _dummyClient() => SupabaseClient(
  'http://localhost',
  'test-anon-key',
  authOptions: const AuthClientOptions(autoRefreshToken: false),
);

class _FakeEvents extends EventsRepository {
  _FakeEvents() : super(_dummyClient());
  int? addedCompanions;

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
    addedCompanions = companions;
  }
}

Widget _app(Widget home, {List overrides = const []}) => ProviderScope(
  overrides: [...overrides],
  child: MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  group('derivedHeadcount', () {
    test('sums confirmed guests plus their companions', () {
      final guests = [
        _g('Anna', GuestState.confirmat, companions: 2),
        _g('Bru', GuestState.confirmat),
      ];
      expect(derivedHeadcount(guests), 4);
    });

    test('ignores pending and excused guests, companions included', () {
      final guests = [
        _g('Anna', GuestState.confirmat, companions: 1),
        _g('Cesc', GuestState.pendent, companions: 3),
        _g('Dora', GuestState.excusat, companions: 2),
      ];
      expect(derivedHeadcount(guests), 2);
    });

    test('the host is not counted: an empty list is 0', () {
      expect(derivedHeadcount(const []), 0);
    });
  });

  test('guestPeople and the attendance label count people, not rows', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final guests = [
      _g('Anna', GuestState.confirmat, companions: 2),
      _g('Bru', GuestState.pendent),
    ];
    expect(guestPeople(guests), 4);
    expect(
      guestsAndPeopleLabel(l10n, guests),
      l10n.guestPeopleCountLabel(2, 4),
    );
    // No companions: the plain guest count, unchanged from before.
    expect(
      guestsAndPeopleLabel(l10n, [_g('Bru', GuestState.pendent)]),
      l10n.guestCountLabel(1),
    );
  });

  test('guestNameWithCompanions adds +N only when N > 0', () {
    expect(
      guestNameWithCompanions(_g('Anna', GuestState.pendent, companions: 2)),
      'Anna +2',
    );
    expect(guestNameWithCompanions(_g('Bru', GuestState.pendent)), 'Bru');
  });

  group('data mapping', () {
    test('EventGuest reads companions (0 when absent)', () {
      final row = {
        'id': 'x',
        'name': 'Anna',
        'state': 'confirmat',
        'companions': 3,
      };
      expect(EventGuest.fromRow(row).companions, 3);
      expect(
        EventGuest.fromRow({
          'id': 'y',
          'name': 'B',
          'state': 'pendent',
        }).companions,
        0,
      );
      expect(EventGuest.selectColumns, contains('companions'));
    });

    test('Event reads headcount_mode; unknown/absent means manual', () {
      Map<String, dynamic> row(String? mode) => {
        'id': 'e',
        'group_id': 'g',
        'title': 't',
        'type': 'dinner',
        'format': 'seated',
        'guest_count': 5,
        'headcount_mode': mode,
        'created_at': '2026-12-06T00:00:00Z',
      };
      expect(
        Event.fromRow(row('from_guests')).headcountMode,
        HeadcountMode.fromGuests,
      );
      expect(Event.fromRow(row('manual')).headcountMode, HeadcountMode.manual);
      expect(Event.fromRow(row(null)).headcountMode, HeadcountMode.manual);
      expect(Event.selectColumns, contains('headcount_mode'));
    });

    test('EventDraft round-trips and writes the mode', () {
      final draft = EventDraft.fromEvent(
        _event(mode: HeadcountMode.fromGuests),
      );
      expect(draft.headcountMode, HeadcountMode.fromGuests);
      expect(draft.toRow()['headcount_mode'], 'from_guests');
      expect(EventDraft.empty().toRow()['headcount_mode'], 'manual');
    });
  });

  group('duplicating an event keeps companions', () {
    test('duplicatedGuestRow copies companions', () {
      final row = duplicatedGuestRow(
        {'name': 'Anna', 'state': 'confirmat', 'companions': 2},
        newEventId: 'new',
        groupId: 'g1',
      );
      expect(row['companions'], 2);
      expect(row['state'], 'pendent');
    });

    test('the duplicate reads companions from the source', () {
      expect(duplicatedGuestSourceColumns, contains('companions'));
    });
  });

  test('summary guest group counts people', () {
    const group = SummaryGuestGroup(
      label: 'Confirmed',
      names: ['Anna +2', 'Bru'],
      people: 4,
    );
    expect(group.count, 4);
    const legacy = SummaryGuestGroup(
      label: 'Confirmed',
      names: ['Anna', 'Bru'],
    );
    expect(legacy.count, 2);
  });

  testWidgets('guest list shows +N and counts people', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final guests = [
      _g('Anna', GuestState.confirmat, companions: 2),
      _g('Bru', GuestState.confirmat),
    ];
    await tester.pumpWidget(
      _app(
        Scaffold(body: EventGuestsView(event: _event(guestCount: 2))),
        overrides: [
          eventGuestsProvider('e1').overrideWith((ref) async => guests),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.guestPeopleCountLabel(2, 4)), findsWidgets);
    // Manual 2 planned vs 4 confirmed PEOPLE → over capacity in people.
    expect(find.text(l10n.guestOverCapacityNotice(4, 2)), findsOneWidget);

    await tester.tap(find.text(l10n.guestStateConfirmed));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guest-companions-Anna')), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    expect(find.byKey(const ValueKey('guest-companions-Bru')), findsNothing);
  });

  testWidgets('derived mode hides the over-capacity warning', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final guests = [_g('Anna', GuestState.confirmat, companions: 2)];
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: EventGuestsView(
            event: _event(guestCount: 1, mode: HeadcountMode.fromGuests),
          ),
        ),
        overrides: [
          eventGuestsProvider('e1').overrideWith((ref) async => guests),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.guestOverCapacityNotice(3, 1)), findsNothing);
  });

  testWidgets('guest editor saves the companions from the stepper', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = _FakeEvents();
    await tester.pumpWidget(
      _app(
        const GuestEditorScreen(eventId: 'e1'),
        overrides: [eventsRepositoryProvider.overrideWithValue(fake)],
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Anna');
    final stepper = find.byKey(const ValueKey('guest-companions-stepper'));
    final plus = find.descendant(of: stepper, matching: find.byIcon(Icons.add));
    await tester.tap(plus);
    await tester.pump();
    await tester.tap(plus);
    await tester.pump();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.check));
    await tester.pumpAndSettle();

    expect(fake.addedCompanions, 2);
  });

  group('HeadcountField', () {
    testWidgets('manual: stepper, no hint', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: HeadcountField(
              mode: HeadcountMode.manual,
              manualValue: 6,
              derivedValue: 3,
              onModeChanged: (_) {},
              onManualChanged: (_) {},
            ),
          ),
        ),
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(
        find.byKey(const ValueKey('headcount-manual-stepper')),
        findsOneWidget,
      );
      expect(find.text('6'), findsOneWidget);
      expect(find.text(l10n.headcountDerivedHint), findsNothing);
    });

    testWidgets('derived: read-only live value and the host hint', (
      tester,
    ) async {
      HeadcountMode? picked;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: HeadcountField(
              mode: HeadcountMode.fromGuests,
              manualValue: 6,
              derivedValue: 3,
              onModeChanged: (m) => picked = m,
              onManualChanged: (_) {},
            ),
          ),
        ),
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(
        find.byKey(const ValueKey('headcount-manual-stepper')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('headcount-derived-value')),
        findsOneWidget,
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.text(l10n.headcountDerivedHint), findsOneWidget);

      await tester.tap(find.text(l10n.headcountModeManual));
      expect(picked, HeadcountMode.manual);
    });
  });

  // Guard: the demo clone in force (the last definition across migrations)
  // must carry the two Spec 036 columns, or demo data could never use them.
  test('seed_demo copies companions and headcount_mode', () {
    final files =
        Directory('supabase/migrations')
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.sql'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    final definition = RegExp(
      r'create or replace function public\._seed_demo_into[\s\S]*?\n\$\$;',
      caseSensitive: false,
    );
    String? inForce;
    for (final file in files) {
      final matches = definition.allMatches(file.readAsStringSync());
      if (matches.isNotEmpty) inForce = matches.last.group(0);
    }
    expect(inForce, isNotNull);
    expect(inForce, contains('g.companions'));
    expect(inForce, contains('e.headcount_mode'));
  });
}

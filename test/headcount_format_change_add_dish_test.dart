// Spec 036 §A2 — validation of 1.0.35 on iOS (December 2026): an event in
// "confirmed guests" mode switched from buffet to seated, then a dish is added.
// The servings proposed must be the EFFECTIVE headcount the server holds.
// Real screens end to end: Event tab → save → Menu tab → add dish → sheet.
import 'package:entertain/features/catalog/data/catalog_providers.dart';
import 'package:entertain/features/catalog/data/dish.dart';
import 'package:entertain/features/events/data/event.dart';
import 'package:entertain/features/events/data/event_dish.dart';
import 'package:entertain/features/events/data/event_draft.dart';
import 'package:entertain/features/events/data/event_drink.dart';
import 'package:entertain/features/events/data/event_guest.dart';
import 'package:entertain/features/events/data/events_providers.dart';
import 'package:entertain/features/events/data/events_repository.dart';
import 'package:entertain/features/events/screens/add_dish_to_menu_screen.dart';
import 'package:entertain/features/events/screens/event_detail_screen.dart';
import 'package:entertain/features/events/widgets/event_formatters.dart';
import 'package:entertain/features/photos/data/media.dart';
import 'package:entertain/features/photos/data/media_providers.dart';
import 'package:entertain/l10n/app_localizations.dart';
import 'package:entertain/ui/stepper_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _eventId = 'e1';
const _dish = Dish(
  id: 'dish-1',
  groupId: 'g1',
  name: 'Truita',
  category: DishCategory.starter,
  baseServings: 6,
);

/// The production case: 7 confirmed guests, 2 companions → 9 people; plus
/// excused and pending guests that must not count.
final _guests = [
  for (var i = 0; i < 7; i++)
    EventGuest(
      id: 'c$i',
      name: 'Confirmed $i',
      state: GuestState.confirmat,
      companions: i == 0 ? 2 : 0,
    ),
  const EventGuest(id: 'x1', name: 'Excused 1', state: GuestState.excusat),
  const EventGuest(id: 'x2', name: 'Excused 2', state: GuestState.excusat),
  const EventGuest(id: 'p1', name: 'Pending 1', state: GuestState.pendent),
];

/// Behaves like the database: in `from_guests` mode `guest_count` is always
/// the recount, whatever the client sends (trigger `events_apply_headcount_mode`).
class _ServerLikeEvents extends EventsRepository {
  _ServerLikeEvents()
    : super(
        SupabaseClient(
          'http://localhost',
          'test-anon-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  EventFormat format = EventFormat.buffet;
  HeadcountMode mode = HeadcountMode.fromGuests;
  int manualCount = 12;

  int get _guestCount => mode == HeadcountMode.fromGuests
      ? derivedHeadcountOf(_guests)
      : manualCount;

  Event get _event => Event(
    id: _eventId,
    groupId: 'g1',
    title: 'Sopar',
    type: EventType.dinner,
    format: format,
    guestCount: _guestCount,
    headcountMode: mode,
    createdAt: DateTime(2026, 12, 6),
  );

  @override
  Future<Event> fetchEvent(String id) async => _event;

  @override
  Future<Event> updateEvent(String id, EventDraft draft) async {
    format = draft.format;
    mode = draft.headcountMode;
    if (mode == HeadcountMode.manual) manualCount = draft.guestCount;
    return _event;
  }

  @override
  Future<List<EventGuest>> listEventGuests(String eventId) async => _guests;

  @override
  Future<List<EventDish>> listEventDishes(String eventId) async => const [];

  @override
  Future<List<EventDrink>> listEventDrinks(String eventId) async => const [];

  @override
  Future<void> addDishToEvent({
    required String eventId,
    required String dishId,
    int? servings,
  }) async {}
}

int derivedHeadcountOf(List<EventGuest> guests) => guests
    .where((g) => g.state == GuestState.confirmat)
    .fold(0, (sum, g) => sum + 1 + g.companions);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('confirmed-guests event: buffet → seated, then add a dish → the '
      'proposed servings are the effective headcount (9)', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final repo = _ServerLikeEvents();
    final router = GoRouter(
      initialLocation: '/events/$_eventId',
      routes: [
        GoRoute(
          path: '/events/:id',
          builder: (_, state) => EventDetailScreen(
            eventId: state.pathParameters['id']!,
            focusEventTab: true,
          ),
        ),
        GoRoute(
          path: '/events/:id/add-dish',
          builder: (_, state) =>
              AddDishToMenuScreen(eventId: state.pathParameters['id']!),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventsRepositoryProvider.overrideWithValue(repo),
          eventReadinessProvider.overrideWith((ref) async => {}),
          entityMediaProvider.overrideWith((ref, target) async => <Media>[]),
          dishesListProvider.overrideWith((ref) async => [_dish]),
          entityCoverPathsProvider(
            MediaEntityType.dish,
          ).overrideWith((ref) async => <String, String>{}),
          entityCoverPathsProvider(
            MediaEntityType.drink,
          ).overrideWith((ref) async => <String, String>{}),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Event tab: switch the format to seated and save.
    await tester.tap(find.text(eventFormatLabel(l10n, EventFormat.seated)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.saveAction));
    await tester.pumpAndSettle();
    expect(repo.format, EventFormat.seated);

    // Menu tab → add dish → pick the dish → servings sheet.
    await tester.tap(find.text(l10n.eventTabMenu));
    await tester.pumpAndSettle();
    // The action bar offers "Add to menu", whose chooser leads to "Add dish".
    await tester.tap(find.text(l10n.addToMenuAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.addDishToMenuAction).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Starters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Truita'));
    await tester.pumpAndSettle();

    // The servings sheet is a bottom sheet: its stepper is the last one.
    final sheetStepper = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(StepperField),
    );
    expect(sheetStepper, findsOneWidget);
    expect(tester.widget<StepperField>(sheetStepper).value, 9);
  });

  testWidgets('a stale client copy of the event (buffet, 8) never drives the '
      'proposal: the server value (seated, 9) does', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _ServerLikeEvents()..format = EventFormat.seated;
    final stale = Event(
      id: _eventId,
      groupId: 'g1',
      title: 'Sopar',
      type: EventType.dinner,
      format: EventFormat.buffet,
      guestCount: 8,
      headcountMode: HeadcountMode.fromGuests,
      createdAt: DateTime(2026, 12, 6),
    );
    final router = GoRouter(
      initialLocation: '/menu',
      routes: [
        GoRoute(path: '/menu', builder: (_, _) => const Scaffold(body: Text('MENU'))),
        GoRoute(
          path: '/add',
          builder: (_, _) => const AddDishToMenuScreen(eventId: _eventId),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventsRepositoryProvider.overrideWithValue(repo),
          // The client cache still holds the event as it was before.
          eventByIdProvider(_eventId).overrideWith((ref) async => stale),
          dishesListProvider.overrideWith((ref) async => [_dish]),
          eventDishesProvider(_eventId).overrideWith((ref) async => const []),
          entityCoverPathsProvider(
            MediaEntityType.dish,
          ).overrideWith((ref) async => <String, String>{}),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.push('/add');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Starters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Truita'));
    await tester.pumpAndSettle();

    final sheetStepper = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(StepperField),
    );
    expect(tester.widget<StepperField>(sheetStepper).value, 9);
  });
}

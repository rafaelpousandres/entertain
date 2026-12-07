import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../ui/create_new_tile.dart';
import '../../../ui/section_header.dart';
import '../../catalog/data/catalog_providers.dart';
import '../../catalog/data/dish.dart';
import '../../catalog/data/dish_category.dart';
import '../../photos/data/media.dart';
import '../../photos/data/media_providers.dart';
import '../../photos/data/photo_storage.dart';
import '../../photos/widgets/photo_image.dart';
import '../../shopping/data/shopping_providers.dart';
import '../data/event.dart';
import '../data/events_providers.dart';
import '../data/serving_scale.dart';
import '../widgets/dish_servings_sheet.dart';

/// Add dish to event menu (Specification 004 screen 5 / §3.7). Shows the
/// dish catalog grouped by category; tapping a dish copies it into the
/// event's menu via [EventsRepository.addDishToEvent]. Dishes already in the
/// menu are flagged. Spec 034 §A1: every add goes through a servings step
/// first (which also carries the "second independent copy" notice when the
/// dish is already in the menu).
class AddDishToMenuScreen extends ConsumerStatefulWidget {
  const AddDishToMenuScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<AddDishToMenuScreen> createState() =>
      _AddDishToMenuScreenState();
}

class _AddDishToMenuScreenState extends ConsumerState<AddDishToMenuScreen> {
  bool _adding = false;

  /// Spec 018 §3: create a brand-new dish from within the add flow. Opens the
  /// dish editor in create mode; on save it returns the created dish, which we
  /// add to the event through the same servings step as an existing dish
  /// (Spec 034 §A1) and return to the Menu. Backing out of the editor returns null and leaves
  /// the add list unchanged (§3.3).
  Future<void> _createNew() async {
    if (_adding) return;
    final created = await context.push<Dish>('/dishes/new');
    if (created == null || !mounted) return;
    await _add(created, alreadyInMenu: false);
  }

  /// Spec 034 §A2: create a dish with the AI assistant without leaving the
  /// event. The assistant persists the dish to the catalog (same generate /
  /// review / save and the same `dish_assistant` quota as the catalog entry)
  /// and returns it; it then goes through the servings step like any other
  /// dish. Backing out, or discarding the generated card, adds nothing.
  Future<void> _createWithAi() async {
    if (_adding) return;
    final created = await context.push<Dish>('/ai-dish-assistant?return=dish');
    if (created == null || !mounted) return;
    await _add(created, alreadyInMenu: false);
  }

  Future<void> _add(Dish dish, {required bool alreadyInMenu}) async {
    if (_adding) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // Spec 034 §A1: ask for the servings BEFORE the dish lands on the menu,
    // pre-filled with the default the repository would apply (seated → guest
    // count, otherwise the dish's base servings). The "already in the menu"
    // notice rides on the same sheet, so re-adding is still a single step.
    final servings = await _askServings(dish, alreadyInMenu: alreadyInMenu);
    if (servings == null || !mounted) return;

    setState(() => _adding = true);
    try {
      await ref
          .read(eventsRepositoryProvider)
          .addDishToEvent(
            eventId: widget.eventId,
            dishId: dish.id,
            servings: servings,
          );
      ref.invalidate(eventDishesProvider(widget.eventId));
      // Fixes §2.1/§2.3: keep the shopping panel in sync with the menu so the
      // re-added dish (with any catalog lines added since the first add) shows
      // up there without a restart.
      ref.invalidate(eventShoppingProvider(widget.eventId));
      // Spec 008 §2.4: a new dish adds to-order ingredients, affecting status.
      ref.invalidate(eventReadinessProvider);
      ref.invalidate(eventsListProvider);
      if (!mounted) return;
      context.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _adding = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.addDishError)));
    }
  }

  /// The servings step (Spec 034 §A1). Returns null when the user backs out.
  Future<int?> _askServings(Dish dish, {required bool alreadyInMenu}) async {
    // The event drives the default. Spec 036 §A2: in "confirmed guests" mode
    // the headcount is recomputed by the database whenever the guest list or
    // the event changes, so the proposal reads the event FROM THE SERVER at
    // this moment instead of trusting a client copy that may predate the last
    // recount. The cached event is only a fallback (offline), and the dish's
    // own servings the last resort, so the add is never blocked.
    Event? event;
    try {
      event = await ref
          .read(eventsRepositoryProvider)
          .fetchEvent(widget.eventId);
      // Keep the rest of the app (Event tab, totals) on the same value.
      ref.invalidate(eventByIdProvider(widget.eventId));
    } catch (e) {
      debugPrint('add-dish: fresh event read failed, using cache: $e');
      try {
        event = await ref.read(eventByIdProvider(widget.eventId).future);
      } catch (_) {}
    }
    if (!mounted) return null;
    return showDishServingsSheet(
      context,
      dishName: dish.name,
      initialServings: defaultEventDishServings(
        seated: event?.format == EventFormat.seated,
        guestCount: event?.guestCount ?? dish.baseServings,
        baseServings: dish.baseServings,
      ),
      alreadyInMenu: alreadyInMenu,
      // Only when the format is known: on the last-resort path (no event at
      // all) the sheet makes no claim about where the number comes from.
      notSeated: event != null && event.format != EventFormat.seated,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dishesAsync = ref.watch(dishesListProvider);
    // Spec 025: show the catalog dish cover thumbnails in the picker too.
    final coverPaths =
        ref.watch(entityCoverPathsProvider(MediaEntityType.dish)).value ??
        const <String, String>{};
    final inMenuAsync = ref.watch(eventDishesProvider(widget.eventId));
    final inMenu = <String>{
      for (final d in inMenuAsync.value ?? const [])
        if (d.sourceDishId != null) d.sourceDishId!,
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l10n.addDishPickerTitle, style: AppTypography.sectionTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.backAction,
          onPressed: _adding ? null : () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Spec 018 §3: inline "create new" entry, pinned at the top so
                // it is reachable even when the catalog is empty or still
                // loading.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: CreateNewTile(
                    label: l10n.addScreenCreateDishAction,
                    onTap: _adding ? null : _createNew,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: CreateNewTile(
                    label: l10n.dishAssistantCreateAction,
                    icon: Icons.auto_awesome,
                    onTap: _adding ? null : _createWithAi,
                  ),
                ),
                Expanded(
                  child: dishesAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    ),
                    error: (_, _) => _LoadError(
                      message: l10n.dishesLoadError,
                      onRetry: () => ref.invalidate(dishesListProvider),
                    ),
                    data: (dishes) => dishes.isEmpty
                        ? const _EmptyState()
                        : _DishesByCategory(
                            dishes: dishes,
                            inMenu: inMenu,
                            coverPaths: coverPaths,
                            onTap: (dish) => _add(
                              dish,
                              alreadyInMenu: inMenu.contains(dish.id),
                            ),
                          ),
                  ),
                ),
              ],
            ),
            if (_adding)
              const ColoredBox(
                color: Color(0x33000000),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DishesByCategory extends StatefulWidget {
  const _DishesByCategory({
    required this.dishes,
    required this.inMenu,
    required this.coverPaths,
    required this.onTap,
  });

  final List<Dish> dishes;
  final Set<String> inMenu;

  /// Catalog dish id → cover photo path (absent when none).
  final Map<String, String> coverPaths;
  final ValueChanged<Dish> onTap;

  @override
  State<_DishesByCategory> createState() => _DishesByCategoryState();
}

class _DishesByCategoryState extends State<_DishesByCategory> {
  // Spec 018 §2: align with the catalog / Menu accordion — all categories
  // collapsed on entry, at most one open at a time. Null means all collapsed.
  DishCategory? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byCategory = <DishCategory, List<Dish>>{};
    for (final dish in widget.dishes) {
      byCategory.putIfAbsent(dish.category, () => []).add(dish);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        for (final category in dishCategoryActive)
          if (byCategory[category] != null) ...[
            SectionHeader(
              icon: dishCategoryIcon(category),
              label: dishCategoryLabel(l10n, category),
              count: byCategory[category]!.length,
              expanded: _open == category,
              onToggle: () => setState(
                () => _open = _open == category ? null : category,
              ),
            ),
            if (_open == category)
              for (final dish in byCategory[category]!)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _DishRow(
                    dish: dish,
                    inMenu: widget.inMenu.contains(dish.id),
                    coverPath: widget.coverPaths[dish.id],
                    onTap: () => widget.onTap(dish),
                  ),
                ),
            const SizedBox(height: 4),
          ],
      ],
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.dish,
    required this.inMenu,
    required this.coverPath,
    required this.onTap,
  });

  final Dish dish;
  final bool inMenu;
  final String? coverPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // Spec 025: cover thumbnail when the dish has a photo.
              if (coverPath != null) ...[
                RowPhotoThumb(
                  photoRef: (bucket: PhotoStorage.dishBucket, path: coverPath!),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  dish.name,
                  style: AppTypography.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (inMenu) ...[
                const SizedBox(width: 8),
                _InMenuBadge(label: l10n.dishAlreadyInMenuBadge),
              ],
              const SizedBox(width: 8),
              const Icon(Icons.add, color: AppColors.accentSecondary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _InMenuBadge extends StatelessWidget {
  const _InMenuBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.accentSecondarySoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.accentSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.dishesEmptyTitle,
              style: AppTypography.sectionTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.dishesEmptyBody,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRetry,
              child: Text(
                l10n.retryAction,
                style: AppTypography.button.copyWith(color: AppColors.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

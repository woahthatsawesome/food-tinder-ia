import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/app_store.dart';
import 'models/recipe.dart';
import 'matched_page.dart';
import 'create_recipe_page.dart';
import 'profile_page.dart';
import 'filter_preferences_page.dart';
import 'theme/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Current deck of recipe IDs shown in swipe order
  List<String> deck = [];

  /// Keep deck in sync with filters without re-adding dismissed items:
  /// - If deck is empty, initialize to all filtered IDs (first load)
  /// - Remove any IDs that are no longer in filtered list (filters changed)
  /// - Append any new IDs that appeared (new recipe was added)
  void _syncDeckWith(List<Recipe> filtered) {
    final filteredIds = filtered.map((r) => r.id).toList();

    if (deck.isEmpty) {
      deck = List.of(filteredIds);
      return;
    }

    // Remove IDs that no longer exist
    deck = deck.where((id) => filteredIds.contains(id)).toList();

    // Append new IDs (don’t reinsert ones we already dismissed)
    for (final id in filteredIds) {
      if (!deck.contains(id)) deck.add(id);
    }
  }

  Recipe? _currentRecipeFrom(List<Recipe> list) {
    if (deck.isEmpty) return null;
    final byId = {for (final r in list) r.id: r};
    return byId[deck.first];
  }

  void _advance() {
    if (deck.isNotEmpty) deck.removeAt(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Home'),
        leading: IconButton(
          icon: const Icon(Icons.tune),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FilterPreferencesPage()),
            );
            // Optional: keep this so deck resyncs immediately after returning.
            setState(() {});
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateRecipePage()),
              );
              // Rebuild so new recipe is pulled into deck
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),
        ],
      ),

      //
      body: ValueListenableBuilder<List<Recipe>>(
        valueListenable: AppStore.I.feed,
        builder: (_, __, ___) {
          return ValueListenableBuilder<Filters>(
            valueListenable: AppStore.I.filters,
            builder: (_, __, ___) {
              final list = AppStore.I.filteredFeed;

              if (list.isEmpty) {
                deck = []; // nothing to show
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No recipes match your filters.\nTap + to add one or adjust filters.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              // Keep deck in sync without resetting dismissed cards
              _syncDeckWith(list);

              if (deck.isEmpty) {
                // Can happen briefly after filters changed; show nothing for this frame
                return const SizedBox.shrink();
              }

              final r = _currentRecipeFrom(list);
              if (r == null) {
                // Current ID not found so prune and rebuild
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  setState(() {
                    if (deck.isNotEmpty) {
                      deck.removeAt(0);
                    }
                  });
                });
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Dismissible(
                  key: ValueKey(r.id),

                  // Right swipe: save + quick view (but don’t dismiss)
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      HapticFeedback.mediumImpact();
                      AppStore.I.swipeRight(r);
                      _openQuickView(r);
                      return false; // do NOT dismiss on right
                    }
                    return true; // allow left dismissal
                  },

                  // Left swipe: dismiss card
                  onDismissed: (direction) async {
                    HapticFeedback.selectionClick();
                    AppStore.I.swipeLeft(r);

                    await Future.delayed(const Duration(milliseconds: 50));

                    if (mounted) {
                      setState(_advance);
                    }
                  },

                  // Visual hints
                  background: _swipeBg(Icons.favorite, alignLeft: true),
                  secondaryBackground:
                  _swipeBg(Icons.close, alignLeft: false),

                  child: _RecipeCard(
                    recipe: r,
                    onView: () => _openQuickView(r),
                  ),
                ),
              );
            },
          );
        },
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left button = dislike
              _roundBtn(
                bg: const Color(0xFFF8DE7E),
                icon: Icons.close,
                iconColor: Colors.black87,
                onTap: () {
                  final list = AppStore.I.filteredFeed;
                  if (list.isEmpty || deck.isEmpty) return;
                  final r = _currentRecipeFrom(list);
                  if (r == null) return;
                  HapticFeedback.selectionClick();
                  AppStore.I.swipeLeft(r);
                  setState(_advance);
                },
              ),
              // Right button = like/save
              _roundBtn(
                bg: const Color(0xFFF8DE7E),
                icon: Icons.favorite,
                iconColor: Colors.redAccent,
                onTap: () {
                  final list = AppStore.I.filteredFeed;
                  if (list.isEmpty || deck.isEmpty) return;
                  final r = _currentRecipeFrom(list);
                  if (r == null) return;
                  HapticFeedback.mediumImpact();
                  AppStore.I.swipeRight(r);
                  _openQuickView(r);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _swipeBg(IconData icon, {required bool alignLeft}) {
    return Container(
      alignment: alignLeft ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      color: alignLeft
          ? Colors.green.withOpacity(0.2)
          : Colors.red.withOpacity(0.2),
      child: Icon(icon, size: 32, color: Colors.black54),
    );
  }

  void _openQuickView(Recipe r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(
                r.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text('${r.prepMinutes} min'),
            ]),
            const SizedBox(height: 8),
            const Text(
              'Ingredients:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            ...r.ingredients.map((e) => Text('• $e')),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(
                onPressed: () {
                  AppStore.I.save(r);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Saved to profile')),
                  );
                },
                child: const Text('Save'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MatchedPage(recipe: r),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ]),
            SizedBox(height: MediaQuery.of(ctx).padding.bottom + 8),
          ],
        ),
      ),
    ).whenComplete(() {
      if (!mounted) return;
      setState(_advance); // after like/open, advance to next card
    });
  }

  Widget _roundBtn({
    required Color bg,
    required IconData icon,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(40),
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(icon, size: 28, color: iconColor ?? Colors.black87),
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onView;
  const _RecipeCard({required this.recipe, required this.onView});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: recipe.id,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          color: Colors.grey.shade200,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recipe.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(recipe.cuisine),
                  _chip('${recipe.prepMinutes} min'),
                  if (recipe.vegetarian) _chip('Veg'),
                ],
              ),
              const Spacer(),
              Align(
                alignment: Alignment.bottomRight,
                child: FilledButton(
                  onPressed: onView,
                  child: const Text('View'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.warmYellow,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );
}
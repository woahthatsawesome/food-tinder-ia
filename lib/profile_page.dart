import 'package:flutter/material.dart';
import 'package:flutter_food_tinder/matched_page.dart';
import 'data/app_store.dart';
import 'models/recipe.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    try {
      await AuthService.signOut();
      //
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const _SectionTitle('Your Recipes'),
            const SizedBox(height: 8),
            const _MyRecipesStrip(),
            const SizedBox(height: 16),
            const _SectionTitle('Saved Recipes'),
            const SizedBox(height: 8),
            const _SavedStrip(),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 1,
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Logout',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                onPressed: () => _logout(context),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
}

class _SavedStrip extends StatelessWidget {
  const _SavedStrip({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: AppStore.I.savedIds,
      builder: (_, saved, __) {
        final items = AppStore.I.feed.value.where((r) => saved.contains(r.id)).toList();

        if (items.isEmpty) return const Text('No saved recipes yet.');
        return _hList(items);
      },
    );
  }
}

class _MyRecipesStrip extends StatelessWidget {
  const _MyRecipesStrip({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: AppStore.I.myIds,
      builder: (_, mine, __) {
        final items = AppStore.I.feed.value.where((r) => mine.contains(r.id)).toList();
        if (items.isEmpty) return const Text('You haven’t added any recipes yet.');
        return _hList(items);
      },
    );
  }
}

Widget _hList(List<Recipe> items) {
  return SizedBox(
    height: 130,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (context, i) {
        final recipe = items[i];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MatchedPage(recipe: recipe),
              ),
            );
          },
          child: _Tile(recipe),
        );
      },
    ),
  );
}

class _Tile extends StatelessWidget {
  final Recipe r;
  const _Tile(this.r, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          Text(
            '${r.prepMinutes} min  ${r.vegetarian ? "Veg" : ""}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
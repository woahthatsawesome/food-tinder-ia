import 'package:flutter/material.dart';
import 'package:flutter_food_tinder/profile_page.dart';
import 'models/recipe.dart';
import 'theme/app_theme.dart';
import 'data/app_store.dart';

class MatchedPage extends StatelessWidget {
  final Recipe recipe;
  const MatchedPage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    const red = AppColors.primaryRed;
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: red, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      // Go back to HomePage (root of navigation stack)
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Icon(Icons.home, color: Colors.white),
                  ),
                  const SizedBox(width: 12),

                  const Text(
                    'Bon Appétit!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfilePage()),
                      );
                    },
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: const Icon(Icons.person_outline, size: 20),
                    ),
                  ),
                ],
              )
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Hero(
                tag: recipe.id,
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    color: Colors.grey.shade300,
                    alignment: Alignment.center,
                    child: Text(recipe.title, style: const TextStyle(fontSize: 18)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: red,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(8),
                child: Container(
                  // make inner card fill the red frame
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Description:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text('Prep time: ${recipe.prepMinutes} min'),
                        const SizedBox(height: 16),
                        const Text(
                          'Ingredients:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        ...recipe.ingredients.map((e) => Text('• $e')),
                        const SizedBox(height: 16),
                        const Text(
                          'Steps:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        ...recipe.steps.map((e) => Text('• $e')),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                OutlinedButton(
                  onPressed: () {
                    AppStore.I.save(recipe);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to profile')));
                  },
                  child: const Text('Save'),
                ),
                const SizedBox(width: 12),
                FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

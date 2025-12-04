import 'package:flutter/material.dart';
import 'data/app_store.dart';
import 'models/recipe.dart';
import 'theme/app_theme.dart';

class CreateRecipePage extends StatefulWidget {
  const CreateRecipePage({super.key});
  @override
  State<CreateRecipePage> createState() => _CreateRecipePageState();
}

class _CreateRecipePageState extends State<CreateRecipePage> {
  final titleCtrl = TextEditingController();
  final ingredientsCtrl = TextEditingController();
  final stepsCtrl = TextEditingController();

  // ↓ dropdown value instead of text field
  final List<String> _cuisineOptions = const ['Indian', 'Italian', 'Mexican', 'Asian', 'Other'];
  String? selectedCuisine = 'Italian';

  bool vegetarian = true;
  double prepMinutes = 20;

  @override
  void dispose() {
    titleCtrl.dispose();
    ingredientsCtrl.dispose();
    stepsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Create Recipe')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(labelText: 'Title'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),

          // Cuisine dropdown (matches filter options)
          DropdownButtonFormField<String>(
            value: selectedCuisine,
            decoration: const InputDecoration(labelText: 'Cuisine'),
            items: _cuisineOptions
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => selectedCuisine = v),
          ),
          const SizedBox(height: 12),

          Row(children: [
            const Text('Vegetarian'),
            const SizedBox(width: 8),
            Switch(value: vegetarian, onChanged: (v) => setState(() => vegetarian = v)),
            const Spacer(),
            Text('${prepMinutes.round()} min'),
          ]),
          const Text(
            'Prep Time',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Slider(
            min: 5,
            max: 120,
            divisions: 23,
            value: prepMinutes,
            onChanged: (v) => setState(() => prepMinutes = v),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: ingredientsCtrl,
            decoration: const InputDecoration(labelText: 'Ingredients (comma separated)'),
            minLines: 2,
            maxLines: 4,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),

          TextField(
            controller: stepsCtrl,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            minLines: 4,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Steps (one step per line)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          FilledButton(onPressed: _save, child: const Text('Finished?')),
        ]),
      ),
    );
  }

  void _save() {
    final r = Recipe(
      id: AppStore.I.newId(),
      title: titleCtrl.text.trim().isEmpty ? 'Untitled Recipe' : titleCtrl.text.trim(),
      cuisine: selectedCuisine ?? 'Other', // ← from dropdown
      vegetarian: vegetarian,
      prepMinutes: prepMinutes.round(),
      ingredients: ingredientsCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      steps: stepsCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );

    AppStore.I.addRecipe(r);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recipe created')));
      Navigator.pop(context);
    }
  }
}
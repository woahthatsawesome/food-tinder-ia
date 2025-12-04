import 'package:flutter/material.dart';
import 'data/app_store.dart';
import 'theme/app_theme.dart';

class FilterPreferencesPage extends StatefulWidget {
  const FilterPreferencesPage({super.key});
  @override
  State<FilterPreferencesPage> createState() => _FilterPreferencesPageState();
}

class _FilterPreferencesPageState extends State<FilterPreferencesPage> {
  late bool vegOnly;
  String? cuisine;
  double maxMin = 60;

  @override
  void initState() {
    super.initState();
    final f = AppStore.I.filters.value;
    vegOnly = f.vegOnly;
    cuisine = f.cuisine;
    maxMin = (f.maxMinutes ?? 60).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Filter Preferences')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SwitchListTile(
            value: vegOnly,
            onChanged: (v) => setState(() => vegOnly = v),
            title: const Text('Vegetarian only'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: cuisine,
            decoration: const InputDecoration(labelText: 'Cuisine'),
            items: const [
              DropdownMenuItem(value: null, child: Text('Any')),
              DropdownMenuItem(value: 'Indian', child: Text('Indian')),
              DropdownMenuItem(value: 'Italian', child: Text('Italian')),
              DropdownMenuItem(value: 'Mexican', child: Text('Mexican')),
              DropdownMenuItem(value: 'Asian', child: Text('Asian')),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (v) => setState(() => cuisine = v),
          ),
          const SizedBox(height: 12),
          Text('Max prep time: ${maxMin.round()} min'),
          Slider(min: 5, max: 120, divisions: 23, value: maxMin, onChanged: (v) => setState(() => maxMin = v)),
          const Spacer(),
          FilledButton(
            onPressed: () {
              AppStore.I.setFilters(
                AppStore.I.filters.value.copyWith(
                  vegOnly: vegOnly, cuisine: cuisine, maxMinutes: maxMin.round(),
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ]),
      ),
    );
  }
}

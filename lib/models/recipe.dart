class Recipe {
  final String id;
  final String title;
  final String cuisine;
  final bool vegetarian;
  final int prepMinutes;
  final List<String> ingredients;
  final List<String> steps;
  final String createdByUid;

  const Recipe({
    required this.id,
    required this.title,
    required this.cuisine,
    required this.vegetarian,
    required this.prepMinutes,
    required this.ingredients,
    required this.steps,
    this.createdByUid = 'seed',
  });

  Recipe copyWith({
    String? id, String? title, String? cuisine, bool? vegetarian,
    int? prepMinutes, List<String>? ingredients, List<String>? steps,
    String? createdByUid,
  }) => Recipe(
    id: id ?? this.id,
    title: title ?? this.title,
    cuisine: cuisine ?? this.cuisine,
    vegetarian: vegetarian ?? this.vegetarian,
    prepMinutes: prepMinutes ?? this.prepMinutes,
    ingredients: ingredients ?? this.ingredients,
    steps: steps ?? this.steps,
    createdByUid: createdByUid ?? this.createdByUid,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'cuisine': cuisine,
    'vegetarian': vegetarian,
    'prepMinutes': prepMinutes,
    'ingredients': ingredients,
    'steps': steps,
    'createdByUid': createdByUid,
  };

  factory Recipe.fromMap(Map<String, dynamic> m) => Recipe(
    id: (m['id'] ?? '') as String,
    title: (m['title'] ?? 'Untitled') as String,
    cuisine: (m['cuisine'] ?? 'Other') as String,
    vegetarian: (m['vegetarian'] ?? false) as bool,
    prepMinutes: (m['prepMinutes'] ?? 0) as int,
    ingredients: List<String>.from(m['ingredients'] ?? const []),
    steps: List<String>.from(m['steps'] ?? const []),
    createdByUid: (m['createdByUid'] ?? '') as String,
  );
}
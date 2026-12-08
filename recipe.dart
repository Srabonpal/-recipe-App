class Recipe {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;

  const Recipe({
    required this.id,
    required this.title,
    required this.image,
    required this.readyInMinutes,
    required this.servings,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? 'Untitled Recipe',
      image: json['image'] as String? ?? '',
      readyInMinutes: json['readyInMinutes'] as int? ?? 0,
      servings: json['servings'] as int? ?? 0,
    );
  }
}

class RecipeDetail {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;
  final List<String> ingredients;
  final List<String> instructions;
  final String sourceUrl;

  const RecipeDetail({
    required this.id,
    required this.title,
    required this.image,
    required this.readyInMinutes,
    required this.servings,
    required this.ingredients,
    required this.instructions,
    required this.sourceUrl,
  });

  factory RecipeDetail.fromJson(Map<String, dynamic> json) {
    final ingredientList = json['extendedIngredients'] as List<dynamic>? ?? [];
    final ingredients = ingredientList
        .map((item) => (item as Map<String, dynamic>)['original'] as String? ?? '')
        .where((item) => item.isNotEmpty)
        .toList();

    final rawInstructions = json['analyzedInstructions'] as List<dynamic>? ?? [];
    final instructions = <String>[];

    for (final group in rawInstructions) {
      final steps = (group as Map<String, dynamic>)['steps'] as List<dynamic>? ?? [];
      for (final step in steps) {
        final text = (step as Map<String, dynamic>)['step'] as String? ?? '';
        if (text.isNotEmpty) instructions.add(text);
      }
    }

    if (instructions.isEmpty) {
      final summary = json['summary'] as String? ?? '';
      if (summary.isNotEmpty) instructions.add(summary.replaceAll(RegExp(r'<[^>]*>'), ''));
    }

    return RecipeDetail(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? 'Recipe',
      image: json['image'] as String? ?? '',
      readyInMinutes: json['readyInMinutes'] as int? ?? 0,
      servings: json['servings'] as int? ?? 0,
      ingredients: ingredients,
      instructions: instructions,
      sourceUrl: json['sourceUrl'] as String? ?? '',
    );
  }
}

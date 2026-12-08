import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';

class ApiService {
  static const String apiKey = 'YOUR_SPOONACULAR_API_KEY';
  static const String baseUrl = 'https://api.spoonacular.com';

  static Future<List<Recipe>> searchRecipes({String query = '', String? type}) async {
    final parameters = <String, String>{
      'apiKey': apiKey,
      'query': query,
      'number': '20',
      'addRecipeInformation': 'true',
      'fillIngredients': 'true',
    };

    if (type != null && type.isNotEmpty) {
      parameters['type'] = type;
    }

    final uri = Uri.parse('$baseUrl/recipes/complexSearch').replace(queryParameters: parameters);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Recipe request failed: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = data['results'] as List<dynamic>? ?? [];
    return results.map((item) => Recipe.fromJson(item as Map<String, dynamic>)).toList();
  }

  static Future<RecipeDetail> getRecipeDetails(int id) async {
    final uri = Uri.parse('$baseUrl/recipes/$id/information').replace(
      queryParameters: {
        'apiKey': apiKey,
        'includeNutrition': 'false',
      },
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Recipe details request failed: ${response.statusCode}');
    }

    return RecipeDetail.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}

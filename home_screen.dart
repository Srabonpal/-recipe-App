import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  final List<Map<String, String>> categories = const [
    {'label': 'All', 'type': ''},
    {'label': 'Breakfast', 'type': 'breakfast'},
    {'label': 'Lunch', 'type': 'main course'},
    {'label': 'Dinner', 'type': 'main course'},
    {'label': 'Dessert', 'type': 'dessert'},
    {'label': 'Snack', 'type': 'snack'},
  ];

  List<Recipe> recipes = [];
  bool isLoading = true;
  String? errorMessage;
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    loadRecipes();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadRecipes({String query = '', String? type}) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.searchRecipes(query: query, type: type);
      if (!mounted) return;
      setState(() {
        recipes = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }
  }

  void selectCategory(Map<String, String> category) {
    setState(() => selectedCategory = category['label']!);
    loadRecipes(
      query: searchController.text.trim(),
      type: category['type'],
    );
  }

  void searchRecipes(String value) {
    final category = categories.firstWhere((item) => item['label'] == selectedCategory);
    loadRecipes(query: value.trim(), type: category['type']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hello, Foodie!', style: TextStyle(fontSize: 15, color: Colors.black54)),
                            SizedBox(height: 4),
                            Text('What would you like\nto cook today?', style: TextStyle(fontSize: 27, height: 1.2, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          height: 48,
                          width: 48,
                          decoration: const BoxDecoration(color: Color(0xFFFFE8DF), shape: BoxShape.circle),
                          child: const Icon(Icons.restaurant_menu, color: Color(0xFFFF7043)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: searchRecipes,
                      decoration: InputDecoration(
                        hintText: 'Search recipes...',
                        prefixIcon: const Icon(Icons.search, color: Color(0xFFFF7043)),
                        suffixIcon: IconButton(
                          onPressed: () => searchRecipes(searchController.text),
                          icon: const Icon(Icons.arrow_forward, color: Color(0xFFFF7043)),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text('Categories', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 13),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 9),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final selected = selectedCategory == category['label'];
                          return ChoiceChip(
                            label: Text(category['label']!),
                            selected: selected,
                            onSelected: (_) => selectCategory(category),
                            selectedColor: const Color(0xFFFF7043),
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                            side: BorderSide.none,
                            showCheckmark: false,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 23),
                    Row(
                      children: [
                        const Text('Popular Recipes', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text('${recipes.length} recipes', style: const TextStyle(color: Colors.black45, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
            if (isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator(color: Color(0xFFFF7043))),
              )
            else if (errorMessage != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off, size: 42, color: Color(0xFFFF7043)),
                        const SizedBox(height: 12),
                        Text(errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => loadRecipes(query: searchController.text),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (recipes.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('No recipes found. Try another search.')),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final recipe = recipes[index];
                      return RecipeCard(
                        recipe: recipe,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: recipe.id)),
                          );
                        },
                      );
                    },
                    childCount: recipes.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.70,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import 'youtube_webview_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<RecipeDetail> recipeFuture;

  @override
  void initState() {
    super.initState();
    recipeFuture = ApiService.getRecipeDetails(widget.recipeId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<RecipeDetail>(
        future: recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF7043)));
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Could not load recipe details'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(() => recipeFuture = ApiService.getRecipeDetails(widget.recipeId)),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final recipe = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 290,
                pinned: true,
                backgroundColor: const Color(0xFFFF7043),
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(recipe.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  background: recipe.image.isEmpty
                      ? const ColoredBox(color: Color(0xFFF3E8DF), child: Icon(Icons.restaurant, size: 60))
                      : Image.network(recipe.image, fit: BoxFit.cover),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _InfoTile(icon: Icons.access_time, label: '${recipe.readyInMinutes} min'),
                          const SizedBox(width: 12),
                          _InfoTile(icon: Icons.people_outline, label: '${recipe.servings} servings'),
                        ],
                      ),
                      const SizedBox(height: 25),
                      const Text('Ingredients', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      if (recipe.ingredients.isEmpty)
                        const Text('Ingredients are not available for this recipe.')
                      else
                        ...recipe.ingredients.map(
                          (ingredient) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle, size: 19, color: Color(0xFFFF7043)),
                                const SizedBox(width: 9),
                                Expanded(child: Text(ingredient, style: const TextStyle(fontSize: 14, height: 1.4))),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 22),
                      const Text('Cooking Instructions', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      if (recipe.instructions.isEmpty)
                        const Text('Cooking instructions are not available for this recipe.')
                      else
                        ...List.generate(recipe.instructions.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: const Color(0xFFFFE8DF),
                                  child: Text('${index + 1}', style: const TextStyle(color: Color(0xFFFF7043), fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(width: 11),
                                Expanded(child: Text(recipe.instructions[index], style: const TextStyle(fontSize: 14, height: 1.5))),
                              ],
                            ),
                          );
                        }),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final searchText = Uri.encodeComponent('${recipe.title} recipe');
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => YoutubeWebViewScreen(url: 'https://www.youtube.com/results?search_query=$searchText'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_circle_fill),
                          label: const Text('Watch on YouTube'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF7043),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFFF7043), size: 19),
            const SizedBox(width: 7),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

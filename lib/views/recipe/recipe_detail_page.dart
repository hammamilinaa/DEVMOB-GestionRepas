import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/recipe.dart';
import '../../models/recipe_categories.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/recipe_image.dart';
import 'add_recipe_page.dart';

// Page de détail d'une recette
class RecipeDetailPage extends StatelessWidget {
  final String recipeId;

  const RecipeDetailPage({super.key, required this.recipeId});

  // Affiche 2 au lieu de 2.0, mais garde 1.5
  String _formatQuantity(double q) {
    return q == q.roundToDouble() ? q.toInt().toString() : q.toString();
  }

  // Titre de section
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch : la page se met à jour quand on change le favori ou la recette
    final recipe = context.watch<RecipeProvider>().getById(recipeId);

    // La recette a été supprimée
    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text("Cette recette n'existe plus")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name, overflow: TextOverflow.ellipsis),
        actions: [
          // Cœur favori
          IconButton(
            tooltip: 'Favori',
            icon: Icon(
              recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: recipe.isFavorite ? AppColors.error : AppColors.text,
            ),
            onPressed: () =>
                context.read<RecipeProvider>().toggleFavorite(recipe),
          ),
          // Bouton modifier
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => AddRecipePage(recipe: recipe)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Grande photo (ou icône si la recette n'a pas de photo)
          SizedBox(
            height: 220,
            width: double.infinity,
            child: RecipeImage(path: recipe.imagePath),
          ),

          // Le contenu est centré et limité en largeur sur les grands écrans
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // Nom + catégorie
                    Text(
                      recipe.name,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: categoryColor(recipe.category),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(recipe.category,
                          style: const TextStyle(fontSize: 12)),
                    ),

                    // Description (seulement s'il y en a une)
                    if (recipe.description.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        recipe.description,
                        style: const TextStyle(
                            color: AppColors.textGrey, height: 1.4),
                      ),
                    ],

                    // Ingrédients
                    _sectionTitle('Ingrédients'),
                    if (recipe.ingredients.isEmpty)
                      const Text('Aucun ingrédient',
                          style: TextStyle(color: AppColors.textGrey))
                    else
                      Card(
                        child: Column(
                          children: [
                            for (final i in recipe.ingredients)
                              ListTile(
                                dense: true,
                                leading: const Icon(Icons.circle,
                                    size: 8, color: AppColors.primary),
                                title: Text(i.name),
                                trailing: Text(
                                  '${_formatQuantity(i.quantity)} ${i.unit}',
                                  style: const TextStyle(
                                      color: AppColors.textGrey,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                          ],
                        ),
                      ),

                    // Étapes
                    _sectionTitle('Étapes de préparation'),
                    if (recipe.steps.isEmpty)
                      const Text('Aucune étape',
                          style: TextStyle(color: AppColors.textGrey))
                    else
                      for (var i = 0; i < recipe.steps.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(recipe.steps[i],
                                      style: const TextStyle(height: 1.4)),
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
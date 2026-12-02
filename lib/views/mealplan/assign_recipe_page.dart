import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/meal_plan.dart';
import '../../models/recipe_categories.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';

// Page "Choisir une recette" pour un jour et un repas précis
class AssignRecipePage extends StatefulWidget {
  final DateTime date; // jour choisi dans le calendrier
  final MealSlot slot; // petit-déjeuner, déjeuner ou dîner

  const AssignRecipePage({super.key, required this.date, required this.slot});

  @override
  State<AssignRecipePage> createState() => _AssignRecipePageState();
}

class _AssignRecipePageState extends State<AssignRecipePage> {
  String _query = ''; // texte tapé dans la recherche

  // Assigne la recette choisie, puis revient au calendrier
  Future<void> _select(String recipeId) async {
    await context.read<MealPlanProvider>().assign(
          date: widget.date,
          slot: widget.slot,
          recipeId: recipeId,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = context.watch<RecipeProvider>();
    final recipes = recipeProvider.search(query: _query);

    // Recette déjà planifiée sur ce créneau (pour la repérer dans la liste)
    final current =
        context.watch<MealPlanProvider>().getPlan(widget.date, widget.slot);

    // Date en français : "mercredi 4 novembre"
    final dateLabel = DateFormat('EEEE d MMMM', 'fr_FR').format(widget.date);

    return Scaffold(
      appBar: AppBar(title: const Text('Choisir une recette')),
      body: Column(
        children: [
          // Rappel : quel jour et quel repas
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${widget.slot.label} · $dateLabel',
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // Barre de recherche
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Rechercher une recette',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),

          // Liste des recettes
          Expanded(
            child: recipes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        recipeProvider.recipes.isEmpty
                            ? "Vous n'avez pas encore de recette.\nAjoutez-en depuis l'onglet Recettes."
                            : 'Aucune recette trouvée',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textGrey),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      final selected = current?.recipeId == recipe.id;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () => _select(recipe.id),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: categoryColor(recipe.category),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.restaurant,
                                color: AppColors.primaryDark),
                          ),
                          title: Text(
                            recipe.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            recipe.category,
                            style: const TextStyle(
                                color: AppColors.textGrey, fontSize: 12),
                          ),
                          // Coche verte si c'est la recette déjà choisie
                          trailing: selected
                              ? const Icon(Icons.check_circle,
                                  color: AppColors.primary)
                              : const Icon(Icons.chevron_right,
                                  color: AppColors.textGrey),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
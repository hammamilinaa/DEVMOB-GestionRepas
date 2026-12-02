import 'package:flutter/material.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import '../models/recipe_categories.dart';
import '../theme/app_theme.dart';

// Un créneau de repas : "Petit-déjeuner : Pancakes" ou "Aucun repas planifié"
class MealTile extends StatelessWidget {
  final MealSlot slot;
  final Recipe? recipe; // null = rien de planifié
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const MealTile({
    super.key,
    required this.slot,
    required this.recipe,
    required this.onTap,
    this.onRemove,
  });

  // Une icône différente selon le repas
  IconData get _icon {
    switch (slot) {
      case MealSlot.breakfast:
        return Icons.free_breakfast_outlined;
      case MealSlot.lunch:
        return Icons.restaurant;
      case MealSlot.dinner:
        return Icons.nightlight_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final planned = recipe != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: planned ? categoryColor(recipe!.category) : AppColors.sage,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_icon, color: AppColors.primaryDark),
        ),
        title: Text(slot.label,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          planned ? recipe!.name : 'Aucun repas planifié',
          style: TextStyle(
            color: planned ? AppColors.text : AppColors.textGrey,
            fontSize: 12,
          ),
        ),
        // Croix pour retirer le repas, sinon simple flèche
        trailing: planned && onRemove != null
            ? IconButton(
                tooltip: 'Retirer',
                icon: const Icon(Icons.close, size: 20),
                onPressed: onRemove,
              )
            : const Icon(Icons.chevron_right, color: AppColors.textGrey),
      ),
    );
  }
}
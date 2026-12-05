import '../models/meal_plan.dart';
import '../models/recipe.dart';
import '../models/shopping_item.dart';
import 'storage_service.dart';

// Calcule la liste de courses et garde les cases cochées et les ajouts manuels
class ShoppingService {
  // kg devient g, L devient ml : on peut alors additionner
  String _baseUnit(String unit) {
    switch (unit) {
      case 'kg':
        return 'g';
      case 'L':
      case 'l':
        return 'ml';
      default:
        return unit;
    }
  }

  // Combien vaut 1 de cette unité dans l'unité de base
  double _factor(String unit) {
    switch (unit) {
      case 'kg':
      case 'L':
      case 'l':
        return 1000;
      default:
        return 1;
    }
  }

  // 1250 ml -> 1.25 L ; 1100 g -> 1.1 kg (plus lisible)
  ShoppingItem _readable(ShoppingItem item) {
    if (item.unit == 'g' && item.quantity >= 1000) {
      return item.copyWith(quantity: item.quantity / 1000, unit: 'kg');
    }
    if (item.unit == 'ml' && item.quantity >= 1000) {
      return item.copyWith(quantity: item.quantity / 1000, unit: 'L');
    }
    return item;
  }

  // GÉNÉRATION : additionne les ingrédients de tous les repas planifiés
  List<ShoppingItem> aggregate({
    required List<MealPlan> plans,
    required Recipe? Function(String recipeId) findRecipe,
  }) {
    final totals = <String, ShoppingItem>{};

    for (final plan in plans) {
      final recipe = findRecipe(plan.recipeId);
      if (recipe == null) continue; // recette supprimée : on l'ignore

      for (final ingredient in recipe.ingredients) {
        final unit = _baseUnit(ingredient.unit);
        // Même nom (sans tenir compte des majuscules) + même unité = même ligne
        final key = '${ingredient.name.trim().toLowerCase()}|$unit';
        final quantity = ingredient.quantity * _factor(ingredient.unit);

        final existing = totals[key];
        totals[key] = existing == null
            ? ShoppingItem(
                key: key,
                name: ingredient.name.trim(),
                quantity: quantity,
                unit: unit,
              )
            : existing.copyWith(quantity: existing.quantity + quantity);
      }
    }

    final items = totals.values.map(_readable).toList();
    items.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  // ---------- Cases cochées ----------

  String _checkedKey(String userId, String periodKey, String itemKey) {
    return 'checked:$userId:$periodKey:$itemKey';
  }

  bool isChecked(String userId, String periodKey, String itemKey) {
    final value = StorageService.shopping
        .get(_checkedKey(userId, periodKey, itemKey), defaultValue: false);
    return value == true;
  }

  Future<void> setChecked(
      String userId, String periodKey, String itemKey, bool checked) async {
    final key = _checkedKey(userId, periodKey, itemKey);
    if (checked) {
      await StorageService.shopping.put(key, true);
    } else {
      await StorageService.shopping.delete(key); // on garde la base propre
    }
  }

  // ---------- Produits ajoutés à la main ----------

  String _manualPrefix(String userId) => 'manual:$userId:';

  List<ShoppingItem> getManual(String userId) {
    final prefix = _manualPrefix(userId);
    final items = <ShoppingItem>[];
    for (final key in StorageService.shopping.keys) {
      if (key is String && key.startsWith(prefix)) {
        items.add(ShoppingItem.fromMap(StorageService.shopping.get(key) as Map));
      }
    }
    return items;
  }

  Future<void> saveManual(String userId, ShoppingItem item) async {
    await StorageService.shopping
        .put('${_manualPrefix(userId)}${item.key}', item.toMap());
  }

  Future<void> deleteManual(String userId, ShoppingItem item) async {
    await StorageService.shopping.delete('${_manualPrefix(userId)}${item.key}');
  }
}
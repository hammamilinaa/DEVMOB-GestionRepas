import 'package:devmob_gestion_repas/models/ingredient.dart';
import 'package:devmob_gestion_repas/models/meal_plan.dart';
import 'package:devmob_gestion_repas/models/recipe.dart';
import 'package:devmob_gestion_repas/models/shopping_item.dart';
import 'package:devmob_gestion_repas/services/shopping_service.dart';
import 'package:flutter_test/flutter_test.dart';

// Crée une recette de test
Recipe _recipe(String id, List<Ingredient> ingredients) {
  return Recipe(
    id: id,
    userId: 'u1',
    name: 'Recette $id',
    description: '',
    category: 'Déjeuner',
    ingredients: ingredients,
    steps: [],
  );
}

// Crée un repas planifié de test
MealPlan _plan(String id, String recipeId, MealSlot slot) {
  return MealPlan(
    id: id,
    userId: 'u1',
    date: '2026-11-05',
    slot: slot,
    recipeId: recipeId,
  );
}

// Retrouve un produit par son nom
ShoppingItem _byName(List<ShoppingItem> items, String name) {
  return items.firstWhere((i) => i.name.toLowerCase() == name.toLowerCase());
}

void main() {
  final service = ShoppingService();

  final recipes = {
    'r1': _recipe('r1', [
      Ingredient(name: 'Farine', quantity: 200, unit: 'g'),
      Ingredient(name: 'Oeufs', quantity: 2, unit: 'pièce'),
      Ingredient(name: 'Lait', quantity: 250, unit: 'ml'),
    ]),
    'r2': _recipe('r2', [
      Ingredient(name: 'farine ', quantity: 0.9, unit: 'kg'),
      Ingredient(name: 'oeufs', quantity: 3, unit: 'pièce'),
      Ingredient(name: 'Lait', quantity: 1, unit: 'L'),
    ]),
  };

  test('additionne les ingredients et convertit les unites', () {
    final items = service.aggregate(
      plans: [
        _plan('p1', 'r1', MealSlot.breakfast),
        _plan('p2', 'r2', MealSlot.dinner),
      ],
      findRecipe: (id) => recipes[id],
    );

    expect(items.length, 3);

    final farine = _byName(items, 'Farine');
    expect(farine.unit, 'kg');
    expect(farine.quantity, closeTo(1.1, 0.001)); // 200 g + 0,9 kg

    final oeufs = _byName(items, 'Oeufs');
    expect(oeufs.unit, 'pièce');
    expect(oeufs.quantity, 5); // 2 + 3

    final lait = _byName(items, 'Lait');
    expect(lait.unit, 'L');
    expect(lait.quantity, closeTo(1.25, 0.001)); // 250 ml + 1 L
  });

  test('garde les petites quantites en g et ml', () {
    final items = service.aggregate(
      plans: [_plan('p1', 'r1', MealSlot.lunch)],
      findRecipe: (id) => recipes[id],
    );

    expect(_byName(items, 'Farine').unit, 'g');
    expect(_byName(items, 'Farine').quantity, 200);
    expect(_byName(items, 'Lait').unit, 'ml');
  });

  test('une meme recette planifiee deux fois compte deux fois', () {
    final items = service.aggregate(
      plans: [
        _plan('p1', 'r1', MealSlot.breakfast),
        _plan('p2', 'r1', MealSlot.dinner),
      ],
      findRecipe: (id) => recipes[id],
    );

    expect(_byName(items, 'Oeufs').quantity, 4);
  });

  test('aucun repas planifie donne une liste vide', () {
    final items = service.aggregate(
      plans: [],
      findRecipe: (id) => recipes[id],
    );

    expect(items, isEmpty);
  });

  test('une recette introuvable est ignoree', () {
    final items = service.aggregate(
      plans: [_plan('p1', 'inconnue', MealSlot.lunch)],
      findRecipe: (id) => recipes[id],
    );

    expect(items, isEmpty);
  });
}
import 'package:devmob_gestion_repas/models/ingredient.dart';
import 'package:devmob_gestion_repas/models/meal_plan.dart';
import 'package:devmob_gestion_repas/models/recipe.dart';
import 'package:devmob_gestion_repas/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Recipe : toMap puis fromMap redonne la même recette', () {
    final recipe = Recipe(
      id: 'r1',
      userId: 'u1',
      name: 'Poulet au curry',
      description: 'Facile',
      category: 'Dîner',
      ingredients: [
        Ingredient(name: 'Poulet', quantity: 500, unit: 'g'),
        Ingredient(name: 'Riz', quantity: 1.5, unit: 'kg'),
      ],
      steps: ['Couper', 'Cuire'],
      imagePath: 'photo.jpg',
      isFavorite: true,
    );

    final copy = Recipe.fromMap(recipe.toMap());

    expect(copy.id, 'r1');
    expect(copy.name, 'Poulet au curry');
    expect(copy.category, 'Dîner');
    expect(copy.ingredients.length, 2);
    expect(copy.ingredients[1].quantity, 1.5);
    expect(copy.steps, ['Couper', 'Cuire']);
    expect(copy.imagePath, 'photo.jpg');
    expect(copy.isFavorite, isTrue);
  });

  test('Recipe : copyWith change seulement le favori', () {
    final recipe = Recipe(
      id: 'r1',
      userId: 'u1',
      name: 'Salade',
      description: '',
      category: 'Déjeuner',
      ingredients: [],
      steps: [],
    );

    final favorite = recipe.copyWith(isFavorite: true);

    expect(recipe.isFavorite, isFalse);
    expect(favorite.isFavorite, isTrue);
    expect(favorite.name, 'Salade');
  });

  test('MealPlan : toMap puis fromMap garde le créneau', () {
    final plan = MealPlan(
      id: 'p1',
      userId: 'u1',
      date: '2026-11-05',
      slot: MealSlot.dinner,
      recipeId: 'r1',
    );

    final copy = MealPlan.fromMap(plan.toMap());

    expect(copy.slot, MealSlot.dinner);
    expect(copy.date, '2026-11-05');
    expect(copy.recipeId, 'r1');
  });

  test('MealSlot : les noms français', () {
    expect(MealSlot.breakfast.label, 'Petit-déjeuner');
    expect(MealSlot.lunch.label, 'Déjeuner');
    expect(MealSlot.dinner.label, 'Dîner');
  });

  test('AppUser : toMap puis fromMap', () {
    final user = AppUser(
      id: 'u1',
      name: 'Ahmed',
      email: 'ahmed@exemple.com',
      passwordHash: 'abc123',
    );

    final copy = AppUser.fromMap(user.toMap());

    expect(copy.name, 'Ahmed');
    expect(copy.email, 'ahmed@exemple.com');
    expect(copy.passwordHash, 'abc123');
  });
}
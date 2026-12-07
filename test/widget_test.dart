import 'package:devmob_gestion_repas/models/ingredient.dart';
import 'package:devmob_gestion_repas/models/meal_plan.dart';
import 'package:devmob_gestion_repas/models/recipe.dart';
import 'package:devmob_gestion_repas/widgets/meal_tile.dart';
import 'package:devmob_gestion_repas/widgets/recipe_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Recette utilisée dans les tests
Recipe _recipe({bool favorite = false}) {
  return Recipe(
    id: 'r1',
    userId: 'u1',
    name: 'Pancakes aux fruits',
    description: 'Un petit-déjeuner gourmand',
    category: 'Petit-déjeuner',
    ingredients: [Ingredient(name: 'Farine', quantity: 200, unit: 'g')],
    steps: ['Mélanger', 'Cuire'],
    isFavorite: favorite,
  );
}

void main() {
  group('MealTile', () {
    testWidgets('affiche "Aucun repas planifié" quand le créneau est vide',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: MealTile(slot: MealSlot.lunch, recipe: null, onTap: () {}),
        ),
      ));

      expect(find.text('Déjeuner'), findsOneWidget);
      expect(find.text('Aucun repas planifié'), findsOneWidget);
    });

    testWidgets('affiche le nom de la recette planifiée', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: MealTile(
            slot: MealSlot.breakfast,
            recipe: _recipe(),
            onTap: () {},
            onRemove: () {},
          ),
        ),
      ));

      expect(find.text('Petit-déjeuner'), findsOneWidget);
      expect(find.text('Pancakes aux fruits'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget); // bouton "retirer"
    });

    testWidgets('le bouton retirer appelle onRemove', (tester) async {
      var removed = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: MealTile(
            slot: MealSlot.dinner,
            recipe: _recipe(),
            onTap: () {},
            onRemove: () => removed = true,
          ),
        ),
      ));

      await tester.tap(find.byIcon(Icons.close));
      expect(removed, isTrue);
    });
  });

  group('RecipeCard', () {
    testWidgets('affiche le nom et la catégorie', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 250,
            child: RecipeCard(recipe: _recipe(), onFavorite: () {}),
          ),
        ),
      ));

      expect(find.text('Pancakes aux fruits'), findsOneWidget);
      expect(find.text('Petit-déjeuner'), findsOneWidget);
    });

    testWidgets('le cœur appelle onFavorite', (tester) async {
      var tapped = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 250,
            child: RecipeCard(
              recipe: _recipe(),
              onFavorite: () => tapped = true,
            ),
          ),
        ),
      ));

      await tester.tap(find.byIcon(Icons.favorite_border));
      expect(tapped, isTrue);
    });

    testWidgets('un favori affiche le cœur plein', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 250,
            child: RecipeCard(recipe: _recipe(favorite: true), onFavorite: () {}),
          ),
        ),
      ));

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
    });
  });
}
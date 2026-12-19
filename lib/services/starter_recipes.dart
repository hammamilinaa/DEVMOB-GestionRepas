import '../models/ingredient.dart';
import '../models/recipe.dart';

// Les recettes de départ offertes à chaque nouvel utilisateur
class StarterRecipes {
  static const _folder = 'assets/images';

  // Crée les 8 recettes pour un utilisateur (chacun reçoit ses propres copies)
  static List<Recipe> build(String userId) {
    Recipe make(
      int index,
      String name,
      String description,
      String category,
      String photo,
      List<Ingredient> ingredients,
      List<String> steps,
    ) {
      return Recipe(
        id: '${userId}_starter_$index',
        userId: userId,
        name: name,
        description: description,
        category: category,
        ingredients: ingredients,
        steps: steps,
        imagePath: '$_folder/$photo',
      );
    }

    return [
      make(
        1,
        'Pancakes aux fruits',
        'Des pancakes moelleux, servis avec des fruits rouges.',
        'Petit-déjeuner',
        'pancakes.jpg',
        [
          Ingredient(name: 'Farine', quantity: 200, unit: 'g'),
          Ingredient(name: 'Oeufs', quantity: 2, unit: 'pièce'),
          Ingredient(name: 'Lait', quantity: 250, unit: 'ml'),
          Ingredient(name: 'Fruits rouges', quantity: 100, unit: 'g'),
        ],
        [
          "Mélanger la farine, les oeufs et le lait jusqu'à obtenir une pâte lisse.",
          'Cuire une louche de pâte dans une poêle chaude, 2 minutes par face.',
          'Servir avec les fruits rouges.',
        ],
      ),
      make(
        2,
        'Porridge aux fruits',
        'Un petit-déjeuner chaud et réconfortant.',
        'Petit-déjeuner',
        'porridge.jpg',
        [
          Ingredient(name: "Flocons d'avoine", quantity: 80, unit: 'g'),
          Ingredient(name: 'Lait', quantity: 300, unit: 'ml'),
          Ingredient(name: 'Bananes', quantity: 1, unit: 'pièce'),
          Ingredient(name: 'Miel', quantity: 1, unit: 'c.à.s'),
        ],
        [
          "Chauffer le lait avec les flocons d'avoine pendant 5 minutes.",
          'Verser dans un bol, ajouter la banane en rondelles et le miel.',
        ],
      ),
      make(
        3,
        'Salade de quinoa',
        'Une salade fraîche et complète pour le déjeuner.',
        'Déjeuner',
        'quinoa.jpg',
        [
          Ingredient(name: 'Quinoa', quantity: 250, unit: 'g'),
          Ingredient(name: 'Tomates', quantity: 3, unit: 'pièce'),
          Ingredient(name: 'Concombre', quantity: 1, unit: 'pièce'),
          Ingredient(name: "Huile d'olive", quantity: 2, unit: 'c.à.s'),
        ],
        [
          "Cuire le quinoa 12 minutes dans de l'eau bouillante, puis le laisser refroidir.",
          'Couper les tomates et le concombre en dés.',
          "Mélanger le tout avec l'huile d'olive, du sel et du poivre.",
        ],
      ),
      make(
        4,
        'Pâtes à la tomate',
        'Un classique rapide, prêt en 20 minutes.',
        'Déjeuner',
        'pates.jpg',
        [
          Ingredient(name: 'Pâtes', quantity: 300, unit: 'g'),
          Ingredient(name: 'Tomates', quantity: 4, unit: 'pièce'),
          Ingredient(name: 'Ail', quantity: 2, unit: 'pièce'),
          Ingredient(name: "Huile d'olive", quantity: 2, unit: 'c.à.s'),
        ],
        [
          'Cuire les pâtes selon le temps indiqué sur le paquet.',
          "Faire revenir l'ail dans l'huile, ajouter les tomates coupées et laisser mijoter 10 minutes.",
          'Mélanger les pâtes avec la sauce.',
        ],
      ),
      make(
        5,
        'Poulet au curry',
        'Un plat parfumé et crémeux.',
        'Dîner',
        'curry.jpg',
        [
          Ingredient(name: 'Poulet', quantity: 500, unit: 'g'),
          Ingredient(name: 'Tomates', quantity: 2, unit: 'pièce'),
          Ingredient(name: 'Lait', quantity: 200, unit: 'ml'),
          Ingredient(name: 'Curry', quantity: 2, unit: 'c.à.s'),
          Ingredient(name: 'Riz', quantity: 300, unit: 'g'),
        ],
        [
          'Couper le poulet en morceaux et le faire dorer dans une poêle.',
          'Ajouter le curry, les tomates et le lait, puis laisser mijoter 20 minutes.',
          'Servir avec le riz cuit.',
        ],
      ),
      make(
        6,
        'Soupe de légumes',
        'Une soupe maison, idéale pour le soir.',
        'Dîner',
        'soupe.jpg',
        [
          Ingredient(name: 'Carottes', quantity: 3, unit: 'pièce'),
          Ingredient(name: 'Pommes de terre', quantity: 2, unit: 'pièce'),
          Ingredient(name: 'Oignons', quantity: 1, unit: 'pièce'),
          Ingredient(name: 'Courgettes', quantity: 2, unit: 'pièce'),
        ],
        [
          'Éplucher et couper tous les légumes en morceaux.',
          "Les faire cuire 25 minutes dans 1 litre d'eau salée.",
          "Mixer jusqu'à obtenir une texture lisse.",
        ],
      ),
      make(
        7,
        'Tarte aux pommes',
        'Une tarte dorée, parfaite pour le goûter.',
        'Dessert',
        'tarte.jpg',
        [
          Ingredient(name: 'Farine', quantity: 0.3, unit: 'kg'),
          Ingredient(name: 'Oeufs', quantity: 3, unit: 'pièce'),
          Ingredient(name: 'Pommes', quantity: 4, unit: 'pièce'),
          Ingredient(name: 'Sucre', quantity: 100, unit: 'g'),
        ],
        [
          "Préparer la pâte avec la farine, un oeuf et un peu d'eau, puis l'étaler dans un moule.",
          'Disposer les pommes en tranches et saupoudrer de sucre.',
          'Cuire 35 minutes à 180 °C.',
        ],
      ),
      make(
        8,
        'Mousse au chocolat',
        'Une mousse légère et intense.',
        'Dessert',
        'mousse.jpg',
        [
          Ingredient(name: 'Chocolat noir', quantity: 200, unit: 'g'),
          Ingredient(name: 'Oeufs', quantity: 4, unit: 'pièce'),
          Ingredient(name: 'Sucre', quantity: 30, unit: 'g'),
        ],
        [
          "Faire fondre le chocolat, puis incorporer les jaunes d'oeufs.",
          'Monter les blancs en neige avec le sucre.',
          'Mélanger délicatement et laisser prendre 3 heures au frais.',
        ],
      ),
    ];
  }
}
# GestionRepas 🍽️

Application mobile Flutter de **gestion de repas et de menus hebdomadaires** (Projet 11, DEVMOB).

Elle permet de planifier ses repas de la semaine, de gérer ses recettes avec leurs ingrédients et de générer automatiquement sa liste de courses.

🎨 **Maquette Figma** : [(https://www.figma.com/design/68tsL4aUBlLDpTQ9WRC8Sq/DEVMOB-GestionRepas?node-id=0-1&t=wQFIuMwCWDf0eTCf-0)]

## Fonctionnalités

- **Authentification** : inscription, connexion, déconnexion. Chaque utilisateur a son propre espace de recettes et de menus. Les mots de passe sont enregistrés sous forme d'empreinte SHA-256.
- **Recettes** : nom, description, catégorie (petit-déjeuner, déjeuner, dîner, dessert), ingrédients avec quantité et unité, étapes, photo facultative. Recherche et filtre par catégorie.
- **Favoris** : bouton cœur sur chaque recette et page dédiée.
- **Planification** : calendrier hebdomadaire (`table_calendar`) avec 3 créneaux par jour, assignation d'une recette à chaque créneau.
- **Drag and drop** : un repas se déplace (ou s'échange) vers un autre créneau ou un autre jour en le maintenant appuyé.
- **Liste de courses générée** : les ingrédients des repas planifiés de la semaine sont additionnés automatiquement, avec conversion des unités (200 g + 0,9 kg = 1,1 kg). Cases à cocher et ajout de produits à la main.
- **Profil** : statistiques (recettes, favoris, repas planifiés), modification du nom, déconnexion.

## Architecture

Séparation en couches, avec `provider` pour la gestion d'état :

```
lib/
├── models/       # User, Recipe, Ingredient, MealPlan, ShoppingItem
├── services/     # AuthService, RecipeService, MealPlanService, ShoppingService, StorageService
├── providers/    # AuthProvider, RecipeProvider, MealPlanProvider, ShoppingProvider
├── views/        # auth, home, recipe, mealplan, shopping, profile
├── widgets/      # RecipeCard, MealTile
├── theme/        # couleurs et thème (repris de la maquette Figma)
└── main.dart
```

- **Models** : données et conversion en `Map` pour Hive.
- **Services** : accès à la base locale et calculs (sans interface).
- **Providers** : état en mémoire, qui prévient les écrans.
- **Views et widgets** : interface.

## Technologies

| Besoin | Package |
|---|---|
| Gestion d'état | `provider` |
| Stockage local | `hive`, `hive_flutter` |
| Calendrier | `table_calendar` |
| Photo | `image_picker` |
| Identifiants, hachage | `uuid`, `crypto` |
| Dates en français | `intl` |
| Tests | `flutter_test` |

## Lancer le projet

Prérequis : Flutter installé (`flutter doctor`).

```bash
git clone https://github.com/hammamilinaa/DEVMOB-GestionRepas.git
cd DEVMOB-GestionRepas
flutter pub get
flutter run -d chrome --web-port=5000
```

> Sur le web, les données sont enregistrées dans le navigateur, **par adresse**. Utilise toujours le même port pour retrouver tes comptes et tes recettes. Sur téléphone, les données sont conservées normalement.

### Générer l'APK

```bash
flutter build apk --release
```

Le fichier est créé dans `build/app/outputs/flutter-apk/app-release.apk`.

## Tests

```bash
flutter test
```

Les tests couvrent :

- le calcul de la liste de courses (addition, conversion d'unités, cas limites),
- la conversion des modèles (Recipe, MealPlan, AppUser),
- les widgets `MealTile` et `RecipeCard`.

## Auteur

Projet réalisé dans le cadre du module de développement mobile (Flutter).
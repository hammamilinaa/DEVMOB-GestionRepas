# GestionRepas 🍽️

Application Flutter de **gestion de repas et de menus hebdomadaires** (Projet 11, DEVMOB).

Elle permet de planifier ses repas de la semaine, de gérer ses recettes avec leurs ingrédients et de générer automatiquement sa liste de courses.

- 🎨 **Maquette Figma** : [Voir la maquette](https://www.figma.com/design/68tsL4aUBlLDpTQ9WRC8Sq/DEVMOB-GestionRepas?node-id=0-1&t=wQFIuMwCWDf0eTCf-0)
- 🌐 **Démo en ligne** : [hammamilinaa.github.io/DEVMOB-GestionRepas](https://hammamilinaa.github.io/DEVMOB-GestionRepas/)

## Fonctionnalités

- **Authentification** : inscription, connexion, déconnexion. Chaque utilisateur a son propre espace de recettes et de menus. Les mots de passe sont enregistrés sous forme d'empreinte SHA-256.
- **Recettes** : nom, description, catégorie (petit-déjeuner, déjeuner, dîner, dessert), ingrédients avec quantité et unité, étapes, photo facultative. Recherche et filtre par catégorie.
- **Recettes de départ** : chaque nouvel utilisateur reçoit 8 recettes avec photos (2 par catégorie). Il peut les modifier ou les supprimer.
- **Favoris** : bouton cœur sur chaque recette, page dédiée et raccourci depuis l'accueil.
- **Planification** : calendrier hebdomadaire (`table_calendar`) avec 3 créneaux par jour et assignation d'une recette à chaque créneau.
  - **Vue Jour** : les 3 repas du jour sélectionné.
  - **Vue Semaine** : liste imbriquée jours → repas → recette, pour voir toute la semaine d'un coup.
- **Drag and drop** : un repas se déplace (ou s'échange) vers un autre créneau ou un autre jour en le maintenant appuyé.
- **Liste de courses générée** : les ingrédients des repas planifiés de la semaine sont additionnés automatiquement, avec conversion des unités (200 g + 0,9 kg = 1,1 kg). Cases à cocher et ajout de produits à la main.
- **Profil** : statistiques (recettes, favoris, repas planifiés), modification du nom, déconnexion.
- **Responsive** : barre de navigation en bas sur téléphone, à gauche sur grand écran, avec un contenu centré.

## Architecture

Séparation en couches, avec `provider` pour la gestion d'état :

```
lib/
├── models/       # User, Recipe, Ingredient, MealPlan, ShoppingItem
├── services/     # AuthService, RecipeService, MealPlanService, ShoppingService,
│                 # StorageService, StarterRecipes
├── providers/    # AuthProvider, RecipeProvider, MealPlanProvider, ShoppingProvider
├── views/        # auth, home, recipe, mealplan, shopping, profile
├── widgets/      # RecipeCard, RecipeImage, MealTile, CalendarMealCell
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

> Sur le web, les données sont enregistrées dans le navigateur, **par adresse**. Utilisez toujours le même port pour retrouver vos comptes et vos recettes. Sur téléphone, les données sont conservées normalement.

## Déploiement

La démonstration est hébergée sur **GitHub Pages** (dossier `docs`). Pour la mettre à jour :

```bash
flutter build web --release --base-href "/DEVMOB-GestionRepas/"
xcopy build\web docs /E /I /Y
git add .
git commit -m "chore: met a jour la demo web"
git push
```

Sous Mac ou Linux, remplacer `xcopy build\web docs /E /I /Y` par `cp -r build/web/* docs/`.

### APK Android (facultatif)

Nécessite le SDK Android (Android Studio) :

```bash
flutter build apk --release
```

Le fichier est créé dans `build/app/outputs/flutter-apk/app-release.apk`.

## Tests

```bash
flutter test
```

16 tests couvrent :

- le calcul de la liste de courses : addition, conversion d'unités, cas limites (5 tests),
- la conversion des modèles `Recipe`, `MealPlan` et `AppUser` (5 tests),
- les widgets `MealTile` et `RecipeCard` (6 tests).

## Limites connues

- Les données sont **locales** : pas de synchronisation entre appareils.
- Sur le web, une photo choisie dans la galerie n'est pas conservée après la fermeture de l'onglet. Les photos des recettes de départ, intégrées à l'appli, ne sont pas concernées.
- L'authentification est locale (SHA-256 sans sel). Pour un usage réel, il faudrait Firebase Auth.
- Sur la démo en ligne, **créez simplement un compte** pour tester : les comptes et les recettes sont enregistrés dans votre navigateur et ne sont pas partagés entre visiteurs.

## Auteur

Projet réalisé dans le cadre du module de développement mobile (Flutter).
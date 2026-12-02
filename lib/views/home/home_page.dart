import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/meal_plan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';
import '../recipe/favorites_page.dart';

// Écran d'accueil : bonjour, 4 raccourcis, repas du jour
class HomePage extends StatelessWidget {
  // Fonction fournie par MainNavigation pour changer d'onglet
  final void Function(int index) onGoToTab;

  const HomePage({super.key, required this.onGoToTab});

  static const _days = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];
  static const _months = [
    'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
    'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'
  ];

  // Date du jour en français : "Lundi 28 avr."
  String _todayLabel() {
    final now = DateTime.now();
    return '${_days[now.weekday - 1]} ${now.day} ${_months[now.month - 1]}';
  }

  // Nom de la recette planifiée aujourd'hui pour ce créneau
  String _recipeName(
      MealPlanProvider plans, RecipeProvider recipes, MealSlot slot) {
    final plan = plans.getPlan(DateTime.now(), slot);
    if (plan == null) return 'Non planifié';
    return recipes.getById(plan.recipeId)?.name ?? 'Non planifié';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final name = user?.name ?? '';
    final mealPlans = context.watch<MealPlanProvider>();
    final recipes = context.watch<RecipeProvider>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            // En-tête : bonjour + initiale du nom
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Bonjour !' : 'Bonjour $name !',
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Qu'allez-vous cuisiner aujourd'hui ?",
                        style: TextStyle(color: AppColors.textGrey),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.sage,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Raccourcis : 2 lignes de 2 cartes
            Row(
              children: [
                Expanded(
                  child: _ShortcutCard(
                    color: AppColors.primary,
                    textColor: Colors.white,
                    icon: Icons.menu_book,
                    title: 'Mes recettes',
                    subtitle: 'Découvrez et gérez vos recettes',
                    onTap: () => onGoToTab(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ShortcutCard(
                    color: AppColors.peach,
                    icon: Icons.calendar_month,
                    title: 'Mon planning',
                    subtitle: 'Planifiez vos repas de la semaine',
                    onTap: () => onGoToTab(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ShortcutCard(
                    color: AppColors.sage,
                    icon: Icons.shopping_cart,
                    title: 'Liste de courses',
                    subtitle: 'Vos ingrédients automatiquement',
                    onTap: () => onGoToTab(3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ShortcutCard(
                    color: AppColors.peach,
                    icon: Icons.favorite,
                    title: 'Mes favoris',
                    subtitle: 'Vos recettes préférées',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const FavoritesPage()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Repas d'aujourd'hui
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Mes repas aujourd'hui",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                Text(_todayLabel(),
                    style: const TextStyle(
                        color: AppColors.textGrey, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            for (final slot in MealSlot.values)
              _TodayMealTile(
                title: slot.label,
                subtitle: _recipeName(mealPlans, recipes, slot),
                onTap: () => onGoToTab(2),
              ),
          ],
        ),
      ),
    );
  }
}

// Carte de raccourci colorée
class _ShortcutCard extends StatelessWidget {
  final Color color;
  final Color textColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ShortcutCard({
    required this.color,
    this.textColor = AppColors.text,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            height: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: textColor),
                const Spacer(),
                Text(title,
                    style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: textColor.withValues(alpha: 0.85),
                        fontSize: 11)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Ligne d'un repas du jour
class _TodayMealTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TodayMealTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.sage,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.restaurant, color: AppColors.primaryDark),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textGrey),
      ),
    );
  }
}
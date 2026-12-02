import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/meal_plan.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meal_tile.dart';
import '../recipe/recipe_detail_page.dart';

// Calendrier des repas : semaine en haut, 3 créneaux du jour en dessous
class MealCalendarPage extends StatefulWidget {
  const MealCalendarPage({super.key});

  @override
  State<MealCalendarPage> createState() => _MealCalendarPageState();
}

class _MealCalendarPageState extends State<MealCalendarPage> {
  DateTime _focusedDay = DateTime.now(); // semaine affichée
  DateTime _selectedDay = DateTime.now(); // jour choisi

  @override
  Widget build(BuildContext context) {
    final plans = context.watch<MealPlanProvider>();
    final recipes = context.watch<RecipeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendrier des repas')),
      body: Column(
        children: [
          // Calendrier en vue semaine
          TableCalendar(
            locale: 'fr_FR',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.week,
            startingDayOfWeek: StartingDayOfWeek.monday,
            availableCalendarFormats: const {CalendarFormat.week: 'Semaine'},
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            // Un point sous chaque jour qui a au moins un repas
            eventLoader: (day) => plans.plansForDate(day),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            onPageChanged: (focused) => _focusedDay = focused,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppColors.sage,
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(color: AppColors.primaryDark),
              markerDecoration: BoxDecoration(
                color: AppColors.primaryDark,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Les 3 créneaux du jour sélectionné
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                for (final slot in MealSlot.values)
                  _buildSlot(context, plans, recipes, slot),
                const SizedBox(height: 12),

                // Bouton "Ajouter un repas" (assignation au commit 16)
                ElevatedButton.icon(
                  onPressed: () => _comingSoon(context),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Ajouter un repas'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Un créneau : affiche la recette planifiée ou "Aucun repas planifié"
  Widget _buildSlot(BuildContext context, MealPlanProvider plans,
      RecipeProvider recipes, MealSlot slot) {
    final plan = plans.getPlan(_selectedDay, slot);
    final recipe = plan == null ? null : recipes.getById(plan.recipeId);

    return MealTile(
      slot: slot,
      recipe: recipe,
      onRemove: plan == null
          ? null
          : () => context.read<MealPlanProvider>().remove(_selectedDay, slot),
      onTap: () {
        if (recipe == null) {
          _comingSoon(context);
        } else {
          // Repas planifié : ouvre la recette
          Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => RecipeDetailPage(recipeId: recipe.id)),
          );
        }
      },
    );
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("L'assignation de recettes arrive bientôt")),
    );
  }
}
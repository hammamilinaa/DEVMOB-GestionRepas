import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/meal_plan.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/meal_tile.dart';
import '../recipe/recipe_detail_page.dart';
import 'assign_recipe_page.dart';

// Ce qu'on transporte pendant le glissement : d'où vient le repas
class _DragData {
  final DateTime date;
  final MealSlot slot;

  const _DragData(this.date, this.slot);
}

// Calendrier des repas : semaine en haut, 3 créneaux du jour en dessous
class MealCalendarPage extends StatefulWidget {
  const MealCalendarPage({super.key});

  @override
  State<MealCalendarPage> createState() => _MealCalendarPageState();
}

class _MealCalendarPageState extends State<MealCalendarPage> {
  DateTime _focusedDay = DateTime.now(); // semaine affichée
  DateTime _selectedDay = DateTime.now(); // jour choisi

  // Ouvre la page "Choisir une recette" pour un créneau du jour sélectionné
  void _openAssign(MealSlot slot) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssignRecipePage(date: _selectedDay, slot: slot),
      ),
    );
  }

  // Bouton "Ajouter un repas" : on choisit d'abord le créneau
  Future<void> _chooseSlot() async {
    final slot = await showModalBottomSheet<MealSlot>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Quel repas ?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            for (final slot in MealSlot.values)
              ListTile(
                title: Text(slot.label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(ctx, slot),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (slot != null && mounted) _openAssign(slot);
  }

  // DÉPLACER un repas (drag and drop) puis confirmer par un message
  Future<void> _move(_DragData from, DateTime toDate, MealSlot toSlot) async {
    await context.read<MealPlanProvider>().move(
          fromDate: from.date,
          fromSlot: from.slot,
          toDate: toDate,
          toSlot: toSlot,
        );
    if (!mounted) return;
    final dayLabel = DateFormat('EEEE d MMMM', 'fr_FR').format(toDate);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Repas déplacé : ${toSlot.label}, $dayLabel')),
    );
  }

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
              markerDecoration: BoxDecoration(
                color: AppColors.primaryDark,
                shape: BoxShape.circle,
              ),
            ),
            // Chaque jour accepte un repas déposé dessus
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focused) => _dayCell(day),
              todayBuilder: (context, day, focused) =>
                  _dayCell(day, today: true),
              selectedBuilder: (context, day, focused) =>
                  _dayCell(day, selected: true),
            ),
          ),
          const SizedBox(height: 4),

          // Les 3 créneaux du jour sélectionné
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                // Petite astuce affichée dès qu'il y a au moins un repas
                if (plans.plans.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Astuce : maintenez un repas appuyé puis glissez-le vers un autre repas ou un autre jour.',
                      style:
                          TextStyle(color: AppColors.textGrey, fontSize: 12),
                    ),
                  ),
                for (final slot in MealSlot.values)
                  _buildSlot(context, plans, recipes, slot),
                const SizedBox(height: 12),

                // Bouton "Ajouter un repas"
                ElevatedButton.icon(
                  onPressed: _chooseSlot,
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

  // Une case du calendrier : accepte un repas déposé sur ce jour
  Widget _dayCell(DateTime day, {bool selected = false, bool today = false}) {
    return DragTarget<_DragData>(
      onWillAcceptWithDetails: (details) =>
          !isSameDay(details.data.date, day),
      // Le repas garde son créneau et change de jour
      onAcceptWithDetails: (details) =>
          _move(details.data, day, details.data.slot),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        Color? background;
        if (hovering) {
          background = AppColors.peach;
        } else if (selected) {
          background = AppColors.primary;
        } else if (today) {
          background = AppColors.sage;
        }

        Color textColor = AppColors.text;
        if (selected && !hovering) {
          textColor = Colors.white;
        } else if (today) {
          textColor = AppColors.primaryDark;
        }

        return Container(
          margin: const EdgeInsets.all(6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border: hovering
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
          ),
          child: Text('${day.day}', style: TextStyle(color: textColor)),
        );
      },
    );
  }

  // Un créneau : repas planifié (déplaçable) ou "Aucun repas planifié"
  Widget _buildSlot(BuildContext context, MealPlanProvider plans,
      RecipeProvider recipes, MealSlot slot) {
    final plan = plans.getPlan(_selectedDay, slot);
    final recipe = plan == null ? null : recipes.getById(plan.recipeId);

    final tile = MealTile(
      slot: slot,
      recipe: recipe,
      onRemove: plan == null
          ? null
          : () => context.read<MealPlanProvider>().remove(_selectedDay, slot),
      onTap: () {
        if (recipe == null) {
          // Créneau vide : on choisit une recette
          _openAssign(slot);
        } else {
          // Repas planifié : ouvre la recette
          Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => RecipeDetailPage(recipeId: recipe.id)),
          );
        }
      },
    );

    // Un repas planifié se déplace en le maintenant appuyé
    Widget content = tile;
    if (recipe != null) {
      final width = (MediaQuery.of(context).size.width - 32).clamp(200.0, 500.0);
      content = LongPressDraggable<_DragData>(
        data: _DragData(_selectedDay, slot),
        // Ce qui suit le doigt ou la souris
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: width,
            child: Opacity(
              opacity: 0.92,
              child: MealTile(slot: slot, recipe: recipe, onTap: () {}),
            ),
          ),
        ),
        // L'emplacement d'origine devient pâle pendant le glissement
        childWhenDragging: Opacity(opacity: 0.35, child: tile),
        child: tile,
      );
    }

    // Chaque créneau accepte un repas déposé dessus
    return DragTarget<_DragData>(
      onWillAcceptWithDetails: (details) => !(isSameDay(
              details.data.date, _selectedDay) &&
          details.data.slot == slot),
      onAcceptWithDetails: (details) => _move(details.data, _selectedDay, slot),
      builder: (context, candidate, rejected) {
        return Container(
          decoration: candidate.isNotEmpty
              ? BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 2),
                  borderRadius: BorderRadius.circular(14),
                )
              : null,
          child: content,
        );
      },
    );
  }
}